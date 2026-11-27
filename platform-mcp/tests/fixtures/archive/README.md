What a request with an archive section (ci/units/fixtures/requests/field-services/pdf-extractor.json plus
"archive": {"retention": "standard"}) renders for dev, against field-services with an archive account per tier
(test_archive.py): the unit's files and its grant instance, as *.expected so no Bicep tooling reads them. Pinned on
purpose: a deliberate change to the render updates these in the same PR.
