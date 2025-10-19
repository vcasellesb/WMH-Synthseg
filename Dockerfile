FROM python:3.11-slim

WORKDIR /wmh-synthseg
ENV FREESURFER_HOME="/wmh-synthseg"

RUN apt-get update && \
    apt-get install --no-install-recommends -y \
    wget \
    git && \
    mkdir models && \
    wget https://ftp.nmr.mgh.harvard.edu/pub/dist/lcnpublic/dist/WMH-SynthSeg/WMH-SynthSeg_v10_231110.pth -O models/WMH-SynthSeg_v10_231110.pth && \
    rm -rf /var/lib/apt/lists/*

# This was copied from: https://stackoverflow.com/a/52269934 (the git part)
RUN git clone --no-checkout --depth=1 --filter=tree:0 https://github.com/freesurfer/freesurfer.git && \
    cd freesurfer && \
    git sparse-checkout set --no-cone /mri_WMHsynthseg && \
    git checkout && \
    cd .. && \
    cp -r freesurfer/mri_WMHsynthseg . && \
    rm -rf freesurfer && \
    pip3 install --upgrade pip && \
    pip3 install --no-cache-dir torch==2.5.1 --index-url https://download.pytorch.org/whl/cpu && \
    pip3 install --no-cache-dir numpy scipy nibabel scikit-image tqdm h5py && \
    git clone --depth=1 https://github.com/wolny/pytorch-3dunet.git && \
    pip install --no-dependencies --no-cache-dir -e ./pytorch-3dunet

ENTRYPOINT [ "python3", "mri_WMHsynthseg/WMHSynthSeg/inference.py" ]