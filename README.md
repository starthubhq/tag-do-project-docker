```docker build -t tag-do-project .     
docker run --rm \
  -e do_access_token="<access_token>" \
  -e do_project_id="<project-id>" \
  -e do_tag_name="<some-tag-name>"
  tag-do-project
```