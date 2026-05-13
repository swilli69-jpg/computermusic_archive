CREATE DATABASE IF NOT EXISTS computermusic_archive;
USE computermusic_archive;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS recording;
DROP TABLE IF EXISTS artifact_repository;
DROP TABLE IF EXISTS artifact_preservation;
DROP TABLE IF EXISTS patch;
DROP TABLE IF EXISTS digital_artifact;
DROP TABLE IF EXISTS compositiontype_tuning;
DROP TABLE IF EXISTS composition_tuning;
DROP TABLE IF EXISTS composition_compositiontype; 
DROP TABLE IF EXISTS composer_composition;
DROP TABLE IF EXISTS composer_software;
DROP TABLE IF EXISTS composition_type;
DROP TABLE IF EXISTS tuning_system;
DROP TABLE IF EXISTS tuning_family;
DROP TABLE IF EXISTS composition;
DROP TABLE IF EXISTS software;
DROP TABLE IF EXISTS composer;
DROP TABLE IF EXISTS source_repository;
DROP TABLE IF EXISTS preservation_status;

CREATE TABLE composer (
composer_id INT NOT NULL AUTO_INCREMENT,
first_name VARCHAR(100) NOT NULL,
last_name VARCHAR(100) NOT NULL,
nationality VARCHAR(100),
birth_year YEAR,
PRIMARY KEY (composer_id)
);

CREATE TABLE software (
software_id INT NOT NULL AUTO_INCREMENT,
software_name VARCHAR(500) NOT NULL,
platform VARCHAR(100),
current_version VARCHAR(100),
status VARCHAR(100),
newest_release_date DATE,
homepage_url VARCHAR(500),
PRIMARY KEY (software_id)
);

CREATE TABLE composition (
composition_id INT NOT NULL AUTO_INCREMENT,
title VARCHAR(100) NOT NULL,
year_created YEAR,
notes VARCHAR(500),
PRIMARY KEY (composition_id)
);

CREATE TABLE composition_type (
composition_type_id INT NOT NULL AUTO_INCREMENT,
effect VARCHAR(100),
sampler VARCHAR(100),
sequencer VARCHAR(100),
sound VARCHAR(100),
algorithmic VARCHAR(100),
utility VARCHAR(100),
description VARCHAR(500),
PRIMARY KEY (composition_type_id)
);

CREATE TABLE tuning_family (
tuning_family_id INT NOT NULL AUTO_INCREMENT,
family_name VARCHAR(100) NOT NULL,
description VARCHAR(500),
PRIMARY KEY (tuning_family_id)
);

CREATE TABLE tuning_system (
tuning_id INT NOT NULL AUTO_INCREMENT,
tuning_family_id INT,
twelve_TET VARCHAR(100),
just_intonation VARCHAR(100),
well_temperament VARCHAR(100),
microtonal VARCHAR(100),
diatonic VARCHAR(100),
description VARCHAR (500),
PRIMARY KEY (tuning_id),
CONSTRAINT fk_tuning_family
FOREIGN KEY (tuning_family_id) REFERENCES 
tuning_family (tuning_family_id)
);

CREATE TABLE source_repository (
source_repository_id INT NOT NULL AUTO_INCREMENT,
url VARCHAR(500) NOT NULL,
notes VARCHAR(500),
PRIMARY KEY (source_repository_id)
);

CREATE TABLE preservation_status (
preservation_status_id INT NOT NULL AUTO_INCREMENT,
status VARCHAR (500) NOT NULL,
description VARCHAR (500),
PRIMARY KEY (preservation_status_id)
);

CREATE TABLE digital_artifact (
artifact_id INT NOT NULL AUTO_INCREMENT,
composition_id INT NOT NULL,
software_id INT NOT NULL,
file_name VARCHAR(500) NOT NULL,
date_created DATE,
notes VARCHAR(500),
PRIMARY KEY (artifact_id),
CONSTRAINT fk_artifact_composition
FOREIGN KEY (composition_id) REFERENCES composition(composition_id),
CONSTRAINT fk_artifact_software
FOREIGN KEY (software_id) REFERENCES software(software_id)
);

CREATE TABLE patch (
patch_id INT NOT NULL AUTO_INCREMENT,
software_id INT NOT NULL,
composition_id INT NOT NULL,
patch_name VARCHAR(200),
file_path VARCHAR(500),
version VARCHAR(100),
notes VARCHAR(500),
PRIMARY KEY (patch_id),
CONSTRAINT fk_patch_software
FOREIGN KEY (software_id) REFERENCES software(software_id),
CONSTRAINT fk_patch_composition
FOREIGN KEY (composition_id) REFERENCES 
composition(composition_id)
);

CREATE TABLE recording (
recording_id INT NOT NULL AUTO_INCREMENT,
composition_id INT NOT NULL,
artifact_id INT,
format VARCHAR(100),
duration VARCHAR(100),
recording_date DATE,
notes VARCHAR(500),
PRIMARY KEY (recording_id),
CONSTRAINT fk_recording_composition
FOREIGN KEY (composition_id) REFERENCES
composition(composition_id),
CONSTRAINT fk_recording_artifact
FOREIGN KEY (artifact_id) REFERENCES 
digital_artifact(artifact_id),
CONSTRAINT uq_recording_artifact
UNIQUE (artifact_id)
);

CREATE TABLE composer_composition(
composer_composition_id INT NOT NULL AUTO_INCREMENT,
composer_id INT NOT NULL,
composition_id INT NOT NULL,
role VARCHAR(100),
PRIMARY KEY (composer_composition_id),
CONSTRAINT uq_composer_composition UNIQUE (composer_id, composition_id),
CONSTRAINT fk_cc_composer
FOREIGN KEY (composer_id) REFERENCES composer(composer_id),
CONSTRAINT fk_cc_composition
FOREIGN KEY (composition_id) REFERENCES 
composition(composition_id)
);

CREATE TABLE composer_software (
composer_software_id INT NOT NULL AUTO_INCREMENT,
composer_id INT NOT NULL,
software_id INT NOT NULL,
PRIMARY KEY (composer_software_id),
CONSTRAINT uq_composer_software UNIQUE (composer_id, software_id),
CONSTRAINT fk_cs_composer
FOREIGN KEY (composer_id) REFERENCES composer(composer_id),
CONSTRAINT fk_cs_software
FOREIGN KEY (software_id) REFERENCES software(software_id)
);

CREATE TABLE composition_compositiontype (
composition_compositiontype_id  INT NOT NULL AUTO_INCREMENT,
composition_id INT NOT NULL,
composition_type_id INT NOT NULL,
PRIMARY KEY (composition_compositiontype_id),
CONSTRAINT uq_composition_compositiontype UNIQUE (composition_id, composition_type_id),
CONSTRAINT fk_cct_composition
FOREIGN KEY (composition_id) REFERENCES composition(composition_id),
CONSTRAINT fk_cct_type
FOREIGN KEY (composition_type_id) REFERENCES composition_Type(composition_type_id)
);

CREATE TABLE composition_tuning (
composition_tuning_id INT NOT NULL AUTO_INCREMENT,
composition_id INT NOT NULL,
tuning_id INT NOT NULL,
PRIMARY KEY (composition_tuning_id),
CONSTRAINT uq_composition_tuning UNIQUE (composition_id, tuning_id),
CONSTRAINT fk_ct_composition
FOREIGN KEY (composition_id) REFERENCES composition(composition_id),
FOREIGN KEY (tuning_id) REFERENCES tuning_system(tuning_id)
);

CREATE TABLE compositiontype_tuning (
compositiontype_tuning_id INT NOT NULL AUTO_INCREMENT,
composition_type_id INT NOT NULL,
tuning_id INT NOT NULL,
PRIMARY KEY (compositiontype_tuning_id),
CONSTRAINT uq_compositiontype_tuning UNIQUE (composition_type_id, tuning_id),
CONSTRAINT fk_ctt_type
FOREIGN KEY (composition_type_id) REFERENCES composition_type(composition_type_id),
CONSTRAINT fk_ctt_tuning
FOREIGN KEY (tuning_id) REFERENCES tuning_system(tuning_id)
);

CREATE TABLE artifact_preservation (
artifact_preservation_id INT NOT NULL AUTO_INCREMENT,
artifact_id INT NOT NULL,
preservation_status_id INT NOT NULL,
status_date DATE,
notes VARCHAR(500),
PRIMARY KEY (artifact_preservation_id),
CONSTRAINT uq_artifact_preservation UNIQUE (artifact_id, preservation_status_id),
CONSTRAINT fk_ap_artifact
FOREIGN KEY (artifact_id) REFERENCES digital_artifact(artifact_id),
CONSTRAINT fk_ap_status
FOREIGN KEY (preservation_status_id) REFERENCES preservation_status(preservation_status_id)
);

CREATE TABLE artifact_repository (
artifact_repository_id INT NOT NULL AUTO_INCREMENT,
artifact_id INT NOT NULL,
source_repository_id INT NOT NULL,
acquired_date DATE,
access_date DATE,
notes VARCHAR(500),
PRIMARY KEY (artifact_repository_id),
CONSTRAINT uq_artifact_repository UNIQUE (artifact_id, source_repository_id),
CONSTRAINT fk_ar_artifact
FOREIGN KEY (artifact_id) REFERENCES digital_artifact(artifact_id),
CONSTRAINT fk_ar_repository
FOREIGN KEY (source_repository_id) REFERENCES source_repository(source_repository_id)
);

USE computermusic_archive;
INSERT INTO composer (first_name, last_name, nationality, birth_year) VALUES 
('Martin', 'Brinkmann', 'German', 1970),
('Pauline', 'Oliveros', 'American', 1932),
('James', 'Tenney', 'American', 1934),
('Eliane', 'Radigue', 'French', 1932),
('Alvin', 'Lucier', 'American', 1931),
('Justin','Yarbrough', NULL, NULL)
;

INSERT INTO software (software_name, platform, current_version, status, newest_release_date, homepage_url) VALUES
('Pure Data', 'Linux/Mac/Windows', '0.56', 'active', '2024-06-01', 'https://puredata.info'),
('SuperCollider', 'Linux/Mac/Windows', '3.13.0', 'active', '2023-03-01', 'https://supercollider.github.io'),
('Csound', 'Linux/Mac/Windows', '6.18.1', 'active', '2023-01-01', 'https://csound.com'),
('Max/MSP', 'Mac/Windows', '8.6', 'active', '2024-01-01', 'https://cycling74.com'),
('Nyquist', 'Linux/Mac/Windows', '3.17', 'active', '2022-09-01', 'https://www.cs.cmu.edu/~music/nyquist');

INSERT INTO composition (title, year_created, notes) VALUES
('chaosmonster1', 2008, 'Frequency and ring modulation based noise generator for Pure Data'),
('grainstates2', 2010, 'Granular sequenced synth with fx; turning everything into an ambient mess since 2001'),
('ginger2', 2012, 'Fractal music generator with fm synthesis'),
('fmdrone1', 2015, 'Drone synth based on 2 operator FM synthesis'),
('bsts', 2018, 'Basic scale based step sequencers and arpeggiators for microtonal exploration'),
('rez14', 2014, 'Endless drone chord generator'),
('wolframdrums1', 2016, '1-dimensional cellular automaton rhythm generator'),
('readymade3a1', 2009, 'Selfsimilar music generator'),
('studio1', 2020, 'Collection of granular sampleloops, synths, audioplayers and noisegenerators'),
('seq453', 2019, 'Rhythmicon inspired sequencer and paraphonic synth');


INSERT INTO tuning_family (family_name, description) VALUES
('Just Intonation', 'Tuning systems based on pure harmonic ratios derived from the overtone series'),
('Equal Temperament', 'Tuning systems dividing the octave into equal steps'),
('Well Temperament', 'Historical temperaments allowing you to play in all keys with varying intervals'),
('Spectral', 'Tuning systems derived from the harmonic spectrum of a specific sound or timbre'),
('Free Intonation', 'Non fixed or continuously variable pitch systems including microtonally inflected playing');

INSERT INTO tuning_system (tuning_family_id, twelve_TET, just_intonation, well_temperament, microtonal, diatonic, description) VALUES
(2, '12-TET', NULL, NULL, NULL, 'diatonic', 'Standard 12-tone equal temperament dividing the octave into twelve equal semitones'),
(1, NULL, '5-limit JI', NULL, NULL, 'diatonic', '5-limit just intonation using ratios derived from primes 2, 3, and 5'),
(1, NULL, '7-limit JI', NULL, 'microtonal', NULL, '7-limit just intonation extending harmonic ratios to include the 7th partial'),
(5, NULL, NULL, NULL, 'microtonal', NULL, 'Free microtonal intonation with continuous pitch variation, no fixed scale'),
(2, NULL, NULL, NULL, '19-TET', NULL, '19-tone equal temperament, dividing the octave into 19 equal steps');

INSERT INTO composition_type (effect, sampler, sequencer, sound, algorithmic, utility, description) VALUES
('ring modulation', NULL, NULL, 'noise', 'chaotic', NULL, 'Feedback and ring modulation noise generation'),
(NULL, 'granular', 'step-sequencer', NULL, 'generative', NULL, 'Granular sampling with sequenced playback'),
(NULL, NULL, NULL, 'FM synthesis', 'fractal', NULL, 'Fractal algorithmic composition using FM synthesis'),
(NULL, NULL, NULL, 'drone', NULL, NULL, 'Sustained drone sound generation'),
(NULL, NULL, 'step-sequencer', NULL, 'algorithmic', NULL, 'Scale-based algorithmic step sequencing');

INSERT INTO source_repository (url, notes) VALUES
('https://www.martin-brinkmann.de/pd-patches.html', 'Martin Brinkmanns personal website hosting downloadable Pure Data patches'),
('https://archive.org', 'Internet Archive; used for preservation copies of legacy patches'),
('https://github.com', 'GitHub repositories for open source computer music projects'),
('https://patchstorage.com', 'Community patch sharing platform for modular and software synthesis'),
('https://sourceforge.net', 'Legacy open source hosting, older computer music project archives');

INSERT INTO preservation_status (status, description) VALUES
('active', 'Artifact is accessible and functional with current software versions'),
('legacy', 'Artifact requires an older software version to run'),
('archived', 'Artifact may be preserved but is no longer maintained'),
('at risk', 'Artifact may be inaccessible due to obsolescence'),
('verified', 'Artifact has been tested and confirmed as being functional as of last access date');

INSERT INTO digital_artifact (composition_id, software_id, file_name, date_created, notes) VALUES 
(1, 1, 'chaosmonster1.pd', '2008-01-01', 'Original Pure Data patch file for chaosmonster1'),
(2, 1, 'grainstates2.pd', '2010-06-01', 'Granular patch'),
(3, 1, 'ginger2.pd', '2012-03-01', 'Fractal FM generator patch'),
(4, 1, 'fmdrone1.pd', '2015-09-01', '2-operator FM drone patch'),
(5, 1, 'bsts1.pd', '2018-04-01', 'Scale based step sequencer patch'),
(6, 1, 'rez14.pd', '2014-07-01', 'Endless drone chord patch'),
(7, 1, 'wolframdrums1.pd', '2016-11-01', 'Cellular automaton drum pattern generator'),
(8, 1, 'readymade3a1.pd', '2009-02-01', 'Selfsimilar music generator patch'),
(9, 1, 'studio1_25g.pd', '2020-05-01', 'Large collection patch, version 25g'),
(10, 1, 'seq453.pd', '2019-08-01', 'Rhythmicon-inspired sequencer patch');

INSERT INTO patch (software_id, composition_id, patch_name, file_path, version, notes) VALUES
(1, 1, 'chaosmonster1', 'https://www.martin-brinkmann.de/pd/chaosmonster1.zip', '1.0', 'Chaosmonster patch'),
(1, 2, 'grainstates2', 'https://www.martin-brinkmann.de/pd/grainstates2.zip', '2.0', 'Granular patch'),
(1, 3, 'ginger2', 'https://www.martin-brinkmann.de/pd/ginger2.zip', '2.0', 'Fractal FM patch'),
(1, 4, 'fmdrone1', 'https://www.martin-brinkmann.de/pd/fmdrone1.zip', '1.0', 'FM drone'),
(1, 5, 'bsts1', 'https://www.martin-brinkmann.de/pd/bsts1.zip', '1.0', 'Step sequencer'),
(1, 6, 'rez14', 'https://www.martin-brinkmann.de/pd/rez14.zip', '1.0', 'Drone chord patch'),
(1, 7, 'wolframdrums1', 'https://www.martin-brinkmann.de/pd/wolframdrums1.zip', '1.0', 'Rhythm generator patch'),
(1, 8, 'readymade3a1', 'https://www.martin-brinkmann.de/pd/readymade3a1r.zip', '1.0', 'Selfsimilar generator patch'),
(1, 9, 'studio1', 'https://www.martin-brinkmann.de/pd/studio1_26b.zip', '1.0', 'Collection of synths and noise generators'),
(1, 10, 'seq453', 'https://www.martin-brinkmann.de/pd/seq453.zip', '1.0', 'Paraphonic synth patch')
;

INSERT INTO recording (composition_id, artifact_id, format, duration, recording_date, notes) VALUES
(1, 1, 'MP3', '4:32', '2008-03-01', 'Live performance recording of chaosmonster1'),
(2, 2, 'FLAC', '12:14', '2010-09-15', 'Studio recording of grainstates2'),
(3, 3, 'WAV', '7:45', '2012-05-20', 'Rendered output of ginger2 patch'),
(4, 4, 'MP3', '18:00', '2015-10-01', 'Extended drone performance recording'),
(5, 5, 'WAV', '5:23', '2018-06-10', 'Demonstration recording of bsts scale sequencer patch'),
(6, NULL, 'FLAC', '22:37', '2014-08-01', 'Continuous drone recording'),
(7, 6, 'MP3', '3:11', '2016-12-01', 'Rhythm generator patch demo'),
(8, 7, 'WAV', '9:50', '2009-04-01', 'Selfsimilar music generator demo'),
(9, 8, 'FLAC', '35:00', '2020-07-01', 'Studio1 live performance'),
(10, 9, 'MP3', '6:18', '2019-09-15', 'Paraphonic synth patch demo')
;

INSERT INTO composer_composition (composer_id, composition_id, role) VALUES
(1, 1, 'composer'),
(1, 2, 'composer'),
(1, 3, 'composer'),
(1, 4, 'composer'),
(1, 5, 'composer'),
(1, 6, 'composer'),
(1, 7, 'composer'),
(1, 8, 'composer'),
(1, 9, 'composer'),
(1, 10, 'composer'),
(2, 6, 'collaborator'),
(3, 4, 'collaborator'),
(4, 6, 'collaborator'),
(5, 7, 'collaborator');

INSERT INTO composer_software (composer_id, software_id) VALUES
(1, 1),
(2, 4),
(2, 3),
(3, 3),
(3, 5),
(4, 4),
(5, 3),
(5, 4);

INSERT INTO composition_compositiontype (composition_id, composition_type_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 4),
(7, 5),
(8, 3),
(9, 2),
(10, 5);

INSERT INTO composition_tuning (composition_id, tuning_id) VALUES
(1, 1),
(2, 1),
(3, 3),
(4, 4),
(5, 2),
(6, 4),
(7, 1),
(8, 3),
(9, 1),
(10, 5);

INSERT INTO compositiontype_tuning (composition_type_id, tuning_id) VALUES
(1, 4),
(2, 1),
(3, 3),
(4, 4),
(5, 2),
(5, 5);

INSERT INTO artifact_preservation (artifact_id, preservation_status_id, status_date, notes) VALUES
(1, 5, '2024-01-15', 'Functional with Pure Data 0.56'),
(2, 5, '2024-01-15', 'Functional with Pure Data 0.56'),
(3, 1, '2023-06-01', 'Active and accessible'),
(4, 1, '2023-06-01', 'Active and accessible'),
(5, 1, '2024-03-01', 'Active; tested with current PD vanilla'),
(6, 2, '2022-01-01', 'Requires older Pure Data version'),
(7, 1, '2023-11-01', 'Active and accessible'),
(8, 3, '2021-05-01', 'Archived; no longer maintained'),
(9, 1, '2024-04-01', 'Active; large bundle, all subpatches verified'),
(10, 5, '2024-02-01', 'Functional')
;

INSERT INTO artifact_repository (artifact_id, source_repository_id, acquired_date, access_date, notes) VALUES
(1, 1, '2008-01-01', '2024-04-01', 'Downloaded from artist website'),
(2, 1, '2010-06-01', '2024-04-01', 'Downloaded from artist website'),
(3, 1, '2012-03-15', '2024-04-01', 'Downloaded from artist website'),
(4, 1, '2015-09-01', '2024-04-01', 'Downloaded from artist website'),
(5, 1, '2018-04-01', '2024-04-01', 'Downloaded from artist website'),
(6, 2, '2016-11-01', '2023-08-15', 'Archived copy retrieved from Internet Archive'),
(7, 1, '2016-11-01', '2024-04-01', 'Downloaded from artist website'),
(8, 2, '2009-02-01', '2023-08-15', 'Archived copy retrieved from Internet Archive'),
(9, 1, '2020-05-01', '2024-04-01', 'Downloaded from artist website'),
(10, 1, '2019-08-01', '2024-04-01', 'Downloaded from artist website');

INSERT INTO composition (title, year_created, notes) VALUES
('Pythagorean Octaves', NULL, 'Pure Data patch demonstrating Pythagorean tuning across octaves');

INSERT INTO digital_artifact (composition_id, software_id, file_name, date_created, notes) VALUES
(11, 1, 'Pythagorean_Octaves.pd', NULL, 'Pure Data patch for Pythagorean tuning exploration; sourced from pdpatchrepo.info');

INSERT INTO patch (software_id, composition_id, patch_name, file_path, version, notes) VALUES
(1, 11, 'Pythagorean_Octaves', 'http://www.pdpatchrepo.info/hurleur/Pythagorean_Octaves.pd', '1.0', 'Pythagorean tuning patch from pdpatchrepo.info');

INSERT INTO source_repository (url, notes) VALUES
('http://www.pdpatchrepo.info', 'Community repository for Pure Data patches');

INSERT INTO tuning_system (tuning_family_id, twelve_TET, just_intonation, well_temperament, microtonal, diatonic, description) VALUES
(1, NULL, 'Pythagorean', NULL, NULL, 'diatonic', 'Pythagorean tuning based on pure perfect fifths (3:2 ratio), generating all intervals by stacking fifths');

INSERT INTO artifact_repository (artifact_id, source_repository_id, acquired_date, access_date, notes) VALUES
(11, 6, NULL, '2024-04-01', 'Downloaded from pdpatchrepo.info');

INSERT INTO artifact_preservation (artifact_id, preservation_status_id, status_date, notes) VALUES
(11, 1, '2024-04-01', 'Active and accessible via pdpatchrepo.info');

INSERT INTO composition_tuning (composition_id, tuning_id) VALUES
(11, 6);

INSERT INTO composition_compositiontype (composition_id, composition_type_id) VALUES
(11, 4);

INSERT INTO composer_composition (composer_id, composition_id, role) VALUES
(6, 11, 'composer');

INSERT INTO composer (first_name, last_name, nationality, birth_year) VALUES
('mid-air', '', NULL, NULL);

INSERT INTO composition (title, year_created, notes) VALUES
('4-Track VariDAC', 2023, '4 channel pass thru with variable bit-depth and sample rate per channel; controllable via MIDI CC');

INSERT INTO digital_artifact (composition_id, software_id, file_name, date_created, notes) VALUES
(12, 1, 'ps_4TRK-VariDAC_2023-696920f305603.pd', '2023-01-01', 'Pure Data vanilla patch; utility for 4-track cassette interfacing with variable bit-depth and sample rate');

INSERT INTO patch (software_id, composition_id, patch_name, file_path, version, notes) VALUES
(1, 12, '4-Track VariDAC', 'https://patchstorage.com/wp-content/uploads/2026/01/ps_4TRK-VariDAC_2023-696920f305603.pd', '0.56', 'Utility patch');

INSERT INTO artifact_repository (artifact_id, source_repository_id, acquired_date, access_date, notes) VALUES
(12, 4, '2023-01-01', '2026-05-06', 'Downloaded from patchstorage.com');

INSERT INTO artifact_preservation (artifact_id, preservation_status_id, status_date, notes) VALUES
(12, 1, '2026-05-06', 'Active and accessible via patchstorage.com');

INSERT INTO composition_type (effect, sampler, sequencer, sound, algorithmic, utility, description) VALUES
(NULL, NULL, NULL, NULL, NULL, 'mixer/passthru', 'Utility patch for audio routing, bit-depth and sample rate manipulation');

INSERT INTO composition_compositiontype (composition_id, composition_type_id) VALUES
(12, 6);

INSERT INTO composer_composition (composer_id, composition_id, role) VALUES
(7, 12, 'composer');

INSERT INTO software (software_name, platform, current_version, status, newest_release_date, homepage_url) VALUES
('VCV Rack', 'Linux/Mac/Windows', '2.6.0', 'active', '2024-01-01', 'https://vcvrack.com');

INSERT INTO composer (first_name, last_name, nationality, birth_year) VALUES
('worker-13', '', NULL, NULL);

INSERT INTO composition (title, year_created, notes) VALUES
('Just and Equal Tuning Example', 2020, 'VCV Rack patch demonstrating the audible difference between Just Intonation and Equal Temperament using NYSTHI Poly Scala Quantizer');

INSERT INTO digital_artifact (composition_id, software_id, file_name, date_created, notes) VALUES
(13, 6, 'just-equal-tuning.vcv', '2020-12-01', 'VCV Rack patch file; uses NYSTHI Poly Scala Quantizer for JI tuning via Scala files');

INSERT INTO patch (software_id, composition_id, patch_name, file_path, version, notes) VALUES
(6, 13, 'Just and Equal Tuning Example', 'https://patchstorage.com/wp-content/uploads/2020/12/just-equal-tuning.vcv', '1', 'Revision 1; DWFTW Public License');

INSERT INTO artifact_repository (artifact_id, source_repository_id, acquired_date, access_date, notes) VALUES
(13, 4, '2020-12-01', '2026-05-09', 'Downloaded from patchstorage.com');

INSERT INTO artifact_preservation (artifact_id, preservation_status_id, status_date, notes) VALUES
(13, 1, '2026-05-09', 'Active and accessible via patchstorage.com');

INSERT INTO composer_composition (composer_id, composition_id, role) VALUES
(8, 13, 'composer');

INSERT INTO composer_software (composer_id, software_id) VALUES
(8, 6);

INSERT INTO composition_type (effect, sampler, sequencer, sound, algorithmic, utility, description) VALUES
(NULL, NULL, NULL, NULL, NULL, NULL, 'Tuning demonstration patch comparing Just Intonation and Equal Temperament');

INSERT INTO composition_compositiontype (composition_id, composition_type_id) VALUES
(13, 7);

INSERT INTO composition_tuning (composition_id, tuning_id) VALUES
(13, 1),
(13, 2);
