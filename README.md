## Set up VM

* Flavor Name: o2.4xlarge
* Flavor ID: 8107
* RAM: 173.4GB
* VCPUs: 60 VCPU
* Disk: 206GB

* float IP: 172.27.21.165
* `ssh ubuntu@172.27.21.165` after adding ssh key to the VM.

## Mount extra volume

extra 6.5T `/data`

```
./mount_volume.sh
```

## Install kmindex

https://tlemane.github.io/kmindex/installation/

At `/home/ubuntu/kmindex`

```
./install_kmindex.sh

```

```
kmindex -h
kmindex v0.6.1

DESCRIPTION
  Index/Query kmtricks bf/cbf matrices

USAGE
  kmindex [build|register|query|query2|merge|index-infos|compress|sum-index|sum-query]

COMMANDS
  build       - Build index.
  register    - Register index.
  query       - Query index.
  query2      - To be used instead of kmindex query when many sub-indexes are registered, i.e. hundreds or thousands.
  merge       - Merge sub-indexes.
  index-infos - Print index informations.
  compress    - Compress index.
  sum-index   - Make a lightweight summarized index, at query time,
                reports only the number samples containing each k-mer. (experimental)
  sum-query   - Query a summarized index. (experimental)
```

```
kmindex-server -h
kmindex-server v0.6.1

DESCRIPTION
  kmindex-server allows to perform queries via POST requests.

```

## Copy data

```
# copy data
rsync -avP gq2@farm22:/lustre/scratch126/tol/teams/jaron/projects/ben_nevis/index/kmindex_data/ /data/index/kmindex_data/

# update path in json
sed -i 's|"path": "/lustre/scratch126/tol/teams/jaron/projects/ben_nevis/index/v0\.4"|"path": "/data/index"|' /data/index/index.json

# link data
for d in /data/index/kmindex_data/*; do ln -s "$d" /data/index/; done

# index data structures
ubuntu@kimviz:/data/index$ tree -L 2 /data/index/
/data/index/
├── index.json
├── index_bck.json
├── kmindex_data
│   ├── tol_assembly_span_27
│   ├── tol_assembly_span_28
│   ├── tol_assembly_span_29
│   ├── tol_assembly_span_30
│   ├── tol_assembly_span_31
│   ├── tol_assembly_span_32
│   ├── tol_assembly_span_33
│   └── tol_assembly_span_36
├── tol_assembly_span_27 -> /data/index/kmindex_data/tol_assembly_span_27
├── tol_assembly_span_28 -> /data/index/kmindex_data/tol_assembly_span_28
├── tol_assembly_span_29 -> /data/index/kmindex_data/tol_assembly_span_29
├── tol_assembly_span_30 -> /data/index/kmindex_data/tol_assembly_span_30
├── tol_assembly_span_31 -> /data/index/kmindex_data/tol_assembly_span_31
├── tol_assembly_span_32 -> /data/index/kmindex_data/tol_assembly_span_32
├── tol_assembly_span_33 -> /data/index/kmindex_data/tol_assembly_span_33
└── tol_assembly_span_36 -> /data/index/kmindex_data/tol_assembly_span_36

```

## Query test

```
/usr/bin/time -f "%E %M" kmindex query2 --index /data/index/ \
--output /home/ubuntu/query/result/ \
--format json --fastx /home/ubuntu/query/Podarcis_melisellensis_GCA_964234825_1.fasta \
--zvalue 6 --threshold 0.2 --threads 32 --verbose debug --names tol_assembly_span_27,tol_assembly_span_28,tol_assembly_span_29,tol_assembly_span_30,tol_assembly_span_31,tol_assembly_span_32,tol_assembly_span_33,tol_assembly_span_36

# don't use fast
--fast

[26/07/24 08:24:17][I:42529] Loading global index: /data/index/
[26/07/24 08:24:17][I:42529] Global index loaded (00s).
[26/07/24 08:24:17][I:42529] Global index: 'index'
[26/07/24 08:24:17][I:42529] Sub-indexes to query: [tol_assembly_span_27,tol_assembly_span_28,tol_assembly_span_29,tol_assembly_span_30,tol_assembly_span_31,tol_assembly_span_32,tol_assembly_span_33,tol_assembly_span_36]
[26/07/24 08:24:17][I:42540] Starting 'tol_assembly_span_36' query (7 samples)
[26/07/24 08:24:17][I:42534] Starting 'tol_assembly_span_30' query (995 samples)
[26/07/24 08:24:17][I:42535] Starting 'tol_assembly_span_29' query (2239 samples)
[26/07/24 08:24:17][I:42533] Starting 'tol_assembly_span_28' query (2191 samples)
[26/07/24 08:24:17][I:42538] Starting 'tol_assembly_span_31' query (427 samples)
[26/07/24 08:24:17][I:42542] Starting 'tol_assembly_span_32' query (75 samples)
[26/07/24 08:24:17][I:42544] Starting 'tol_assembly_span_33' query (25 samples)
[26/07/24 08:24:17][I:42531] Starting 'tol_assembly_span_27' query (1423 samples)
[26/07/24 08:24:17][I:42529] Done (00s).
0:00.07 38880
```

## Create index data2 for for local testing

```
# link the index data, and modify the json and then we can use it to test query locally
mkdir /data/index2

cd /data/index2
ln -snf /data/index/kmindex_data/ /data/index2

for d in /data/index2/kmindex_data/*; do ln -s "$d" /data/index2/; done

# make sure path correct in the /data/index2/index.json
"path": "/data/index2"
```

```
/usr/bin/time -f "%E %M" kmindex query2 --index /data/index2/ \
--output /home/ubuntu/query/result2/ \
--format json --fastx /home/ubuntu/query/Podarcis_melisellensis_GCA_964234825_1.fasta \
--zvalue 6 --threshold 0.2 --threads 32 --verbose debug --names tol_assembly_span_27,tol_assembly_span_28,tol_assembly_span_29,tol_assembly_span_30,tol_assembly_span_31,tol_assembly_span_32,tol_assembly_span_33,tol_assembly_span_36 
```

## Patch index data for Docker

`/data` directory will be be mounted into the Docker container as `/home` and patch the data to be used inside the container.

```
bash patch_index.sh /data/index
```

```
$ tree -L 1 /data/index
/data/index
├── index.json
├── kmindex_data
├── tol_assembly_span_27 -> /home/index/kmindex_data/tol_assembly_span_27
├── tol_assembly_span_28 -> /home/index/kmindex_data/tol_assembly_span_28
├── tol_assembly_span_29 -> /home/index/kmindex_data/tol_assembly_span_29
├── tol_assembly_span_30 -> /home/index/kmindex_data/tol_assembly_span_30
├── tol_assembly_span_31 -> /home/index/kmindex_data/tol_assembly_span_31
├── tol_assembly_span_32 -> /home/index/kmindex_data/tol_assembly_span_32
├── tol_assembly_span_33 -> /home/index/kmindex_data/tol_assembly_span_33
└── tol_assembly_span_36 -> /home/index/kmindex_data/tol_assembly_span_36

2 directories, 9 files
```

## Docker compose
