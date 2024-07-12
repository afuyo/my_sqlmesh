from setuptools import setup, find_packages

setup(
    name='metadatautils',
    version='0.1',
    packages=find_packages(),
    description='A utility package for model metadata',
    author='Your Name',
    author_email='your.email@example.com',
    keywords=['metadata', 'models'],
    install_requires=[
        'PyYAML==6.0.1'
    ],
)
