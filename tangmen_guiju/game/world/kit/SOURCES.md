# 原建模包选件清单

按总控匹配的青溪初晓 main 版，源目录 `青溪初晓·main版/Godot工程/models`。仅复制下列静态节点的顶点、法线、顶点色与三角索引。旧场景平移、关卡、控制器、剧情均未导入。各图实例位置和缩放由本组装配表控制。

## tang_school.glb

SHA256 `cc0fa986bffa9b266dccd46143b7ea97d2044b14370af0187179ef815aa14c01`

|子节点|顶点|三角面|
|---|---:|---:|
|MountainGate|31612|16088|
|RegisterFrame|366|196|
|RegisterBoard|1338|768|
|StaffRack|1332|744|
|BucketL|918|492|
|AncestralHall|15090|7732|
|AncestralRoof|41310|21072|
|EastBelfry|11268|5760|
|WestBelfry|11268|5760|
|WestStandard|3234|1622|
|EastStandard|3234|1622|
|Infirmary|13474|6920|
|InfirmaryRoof|18630|9576|
|Kitchen|13534|6980|
|KitchenRoof|18702|9612|

## luoxia.glb

SHA256 `4eb5fd4a284d0e4bc95eaa4cb7619092dfc792981fd4f7196b25fb267decb627`

|子节点|顶点|三角面|
|---|---:|---:|
|MaplePavilion|19492|10068|
|OldPine|7926|3584|
|StoneLamp|588|300|
|StonePagoda|3336|1772|
|Tablet|516|258|
|TempleWall|7032|3668|

## pharmacy.glb

SHA256 `711c669e0f4375b1102ae7ded8451479f274f3b6a742b236cd42c60c5fef6ed2`

|子节点|顶点|三角面|
|---|---:|---:|
|Counter|5448|3152|
|East|21338|12788|
|North|46440|26256|
|West|21338|12788|

## trades.glb

SHA256 `0544cd0602ce67a5b8fa42995ced31fe8b07f2e99bc233787de25b874b3db643`

|子节点|顶点|三角面|
|---|---:|---:|
|ForgeWest|4802|2792|
|ForgeNorth|10184|6080|
|SilkNorth|8352|4792|
|FeastNorth|28140|16444|

## qinghe.glb

SHA256 `f5fa3fc10c5349e487df045d954ac42eb1a9dc4f000306d0934202cf1ccdd77e`

|子节点|顶点|三角面|
|---|---:|---:|
|WestGate|20848|11488|

## quarters.glb

SHA256 `6e02faa516617b2d6cc28993085ab08eb1484bdf336e7a189c6286de3b5b3864`

|子节点|顶点|三角面|
|---|---:|---:|
|Awning0|1788|1014|
|Awning2|1788|1014|
|Banner|1008|572|
|Barge|5752|3124|
|Cargo|1800|980|
|Festival|4824|2860|
|Garden|3024|1512|
|Handcart|3936|2252|
|House0|17934|9662|
|House1|44382|24150|
|House2|37494|20098|
|House3|16158|8702|
|Lamp|792|476|
|Parasol|2904|1476|
|Remedies|5298|2876|
|Stand0|4180|2442|
|Stand1|4180|2442|
|Stand2|4180|2442|
|Steamer|2472|1444|
|Teahouse|1500|868|
|Wine|1980|1180|
|Wall|888|512|
|Parapet|336|200|

## estate.glb

SHA256 `bdfea0b528056cd28374adc2f210289b0b2f576b5edfd5700c847886406d83d6`

|子节点|顶点|三角面|
|---|---:|---:|
|EastAxle|432|240|
|EastRotor|3504|1808|
|EastTimeBell|8584|4440|
|Incense1|8416|4300|
|PalaceLamp1|760|396|
|ProcessionLamp1|760|396|
|WestWindlass|3564|1892|
|WestForge|15232|7892|
|WestForgeRoof|21986|11228|
|WestRange|13576|7312|
|WestFletcher|15542|7996|
|BannerMapleEast|3326|1668|
|BannerMapleWest|3326|1668|


本分支已提交拆好的 valley.glb。当前仓库 main 的 estate.glb 与上列版本的文件摘要不同。需要重新拆件时，请先按上表核对原始模型，再将原始 models 目录作为参数传给 extract_kit.py。
