#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline=people.map(a=>{
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    [#a.name#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]
  }).join("，")
  let unitline=units.enumerate().map(((i,u))=>[#if units.len()>1{[(#(i+1)) ]}#u.name]).join("；")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:176mm,height:250mm,margin:(top:15mm,bottom:10mm,x:18mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21.25pt,all:true),leading:.265em,spacing:.265em,justify:true)
  let row(c,font:zh-serif,size:10pt,bold:false,space:0pt,where:left)=if has(c){block(width:100%,above:space,below:space,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:.27em,spacing:0pt,justify:false)
    align(where,c)
  })}
  let info=()=>{
    let out=()
    if not meta.is_blind{
      for a in people{if has(a.at("email",default:"")){out.push([#a.name: #a.email])}}
    }
    let v=m(if meta.is_blind{"funding_blind"}else{"funding"})
    if has(v){out.push([基金项目：#v])}
    if out.len()>0{footnote(numbering:_=>[],out.join(parbreak()))}
  }
  row([#meta.title#info()],font:zh-strong,size:17pt,space:5pt,where:center)
  row(byline,font:zh-kai,size:11pt,space:2pt,where:center)
  row(unitline,size:8pt,space:3pt,where:center)
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘 要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if has(m("article_doi")){row([#strong[DOI: ]#m("article_doi")],size:9pt)}
  let cite=s(if meta.is_blind{"dataset-citation-blind"}else{"dataset-citation"})
  if has(cite){row([#strong[数据可用性声明：]#cite],size:9pt,space:4pt)}
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:11.5pt,weight:"bold")
  show heading.where(level:2):set text(size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:3pt,sticky:true)
  show:oni-figures
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)},align:left+horizon,inset:(x:3pt,y:2pt))
  set math.equation(numbering:"(1)",supplement:[式])
  let metadata-table()={
    let names=(
      ("dataset_name","数据集名称"),
      ("dataset_short_name","数据集短名"),
      ("dataset_authors","作者信息"),
      ("dataset_region","地理区域"),
      ("dataset_dates","数据年代"),
      ("dataset_temporal_resolution","时间分辨率"),
      ("dataset_spatial_resolution","空间分辨率"),
      ("dataset_format","数据格式"),
      ("dataset_volume","数据量"),
      ("dataset_components","数据集组成"),
      ("dataset_funding","基金项目"),
      ("dataset_environment","数据计算环境"),
      ("dataset_platform","出版与共享服务平台"),
      ("dataset_address","地址"),
      ("dataset_policy","数据共享政策"),
      ("dataset_search","数据和论文检索系统")
    )
    let data=names.map(((k,n))=>{
      let val=if meta.is_blind and k in ("dataset_authors","dataset_funding","dataset_address"){""}else{m(k)}
      (n,val)
    })
    if data.any(x=>has(x.at(1))){
      let cap=if has(m("dataset_name")){[#m("dataset_name") 元数据简表]}else{[元数据简表]}
      let cells=data.map(((n,v))=>([ #n ],[#v])).flatten()
      figure(table(columns:(1fr,4fr),fill:(x,y)=>if y==0{luma(85%)},stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)}else if y==data.len(){(bottom:1pt)},table.header([条 目],[描 述]),..cells),kind:table,caption:cap)
    }
  }
  let section(k,name)=if has(s(k)){heading(name);s(k)}
  section("introduction",[前言])
  let met=s(if meta.is_blind{"dataset-metadata-blind"}else{"dataset-metadata"})
  let anymeta=("dataset_name","dataset_short_name","dataset_authors","dataset_region","dataset_dates","dataset_temporal_resolution","dataset_spatial_resolution","dataset_format","dataset_volume","dataset_components","dataset_funding","dataset_environment","dataset_platform","dataset_address","dataset_policy","dataset_search").any(k=>has(m(k)) and (not meta.is_blind or k not in ("dataset_authors","dataset_funding","dataset_address")))
  if has(met) or anymeta{
    heading([数据集元数据简介])
    if has(met){met}
    metadata-table()
  }
  section("dataset-methods",[数据研发方法])
  section("dataset-results",[数据结果与验证])
  section("discussion",[讨论和总结])
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  let statement(k,lab)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#strong(lab)#v],size:10pt,space:2pt)}
  }
  statement("author-contributions",[作者分工：])
  statement("competing-interests",[利益冲突声明：])
  statement("ethics-statement",[伦理声明：])
  statement("ai-disclosure",[AI使用声明：])
  if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:8.5pt,leading:3pt,hanging-indent:2em)
  }
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
}
