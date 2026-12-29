#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("data_availability","anonymous_data_availability"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let both-zh=g("manuscript_language")!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and g("manuscript_language")!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:[])}else{slots.at(k,default:[])}
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let en=g("manuscript_language")=="en"
  let title-primary=if en and has(g("title_en")){g("title_en")}else{meta.title}
  let title-secondary=if en{g("title_zh")}else{g("title_en")}
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let names=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}else if en{u}
  }
  let author(a,en:false)={
    let name=if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in names).dedup()
      .map(u=>str(names.position(x=>x==u)+1))
    [#name#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #[#(i+1). ]#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:297mm,margin:(x:25mm,top:25mm,bottom:25mm),columns:1,numbering:"1",number-align:top+right)
  set columns(gutter:22pt)
  set text(font:if en{latin-serif}else{zh-serif},size:12pt,lang:if en{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let heading-matter(english:false,heading-title:none)={
    if has(heading-title){row(heading-title,size:18pt,pitch:26pt,
      font:if english{latin-serif}else{zh-strong},weight:"bold",where:center)}
    if authors.len()>0{
      row(authors.map(a=>author(a,en:english)).join(if english{", "}else{"，"}),
        size:12pt,pitch:18pt,font:if english{latin-serif}else{zh-serif},where:center)
    }
    if names.len()>0 and (not english or names.any(u=>has(en-unit(u)))){
      row([(#units(en:english))],where:center,size:10.5pt,pitch:15.75pt,
        font:if english{latin-serif}else{zh-serif})
    }
    let ab=s(if english==en{"abstract"}else if english{"abstract-en"}else{"abstract-zh"})
    if has(ab){row([#strong(if english{[Abstract:]}else{[摘要：]}) #ab],
      size:12pt,pitch:24pt,font:if english{latin-serif}else{zh-serif})}
    if not english and not en and both-zh{row([另填的中文摘要仍保留在原稿，请合并至主摘要后提交。],size:10.5pt)}
    let keys=if english==en{meta.keywords_list}else if english{meta.keywords_en_list}else{g("keywords_zh").split("；").filter(has)}
    if keys.len()>0{row([#strong(if english{[Keywords:]}else{[关键词：]}) #keys.join(if english{"; "}else{"；"})],
      size:12pt,pitch:24pt,font:if english{latin-serif}else{zh-serif})}
  }
  let note-list(english:false)={
    if named{
      for (k,tag) in (if english{
        (("funding_en","Funding"),("author_bio_en","First author"),("correspondence_en","Corresponding author"))
      }else{
        (("funding","基金项目"),("author_bio","第一作者"),("correspondence","通信作者"))
      }){
        if has(g(k)){row([#tag：#g(k)],size:9pt,pitch:14pt,font:if english{latin-serif}else{zh-serif})}
      }
    }
  }
  let notes=note-list(english:en)
  if has(notes){place(bottom,float:true,clearance:12pt,block(width:100%,{
    line(length:30%,stroke:.5pt)
    notes
  }))}
  heading-matter(english:en,heading-title:title-primary)
  if not en and (has(g("classification")) or has(g("document_code"))){
    row([#if has(g("classification")){[中图分类号：#g("classification")　]}
      #if has(g("document_code")){[文献标识码：#g("document_code")]}],size:10.5pt,pitch:16pt)
  }
  if has(g("received")){row([#if en{[Received: ]}else{[收稿日期：]}#g("received")],size:9pt,pitch:14pt)}
  if has(g("highlights")){row([#strong[Highlights] #g("highlights")],size:10.5pt,pitch:16pt,font:latin-serif)}
  v(9pt)
  let first=s("body").at("children",default:(s("body"),)).find(x=>x.func()==heading and x.depth==1)
  let offset=0
  set heading(numbering:(..nums)=>{
    let a=nums.pos();let n=a.first()-offset
    if n>0{[#numbering("1.1.1.1",n,..a.slice(1))#h(.6em)]}
  },supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:12pt)
  show heading:set block(sticky:true,above:8.7pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let marker=<ncm-endmatter-start>
  let dest=<ncm-endmatter-target>
  let moving(f)=f.kind in (table,image)
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and moving(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      let tag=if r.element.kind==table{if en{[Table]}else{[表]}}else{if en{[Fig.]}else{[图]}}
      if found!=none{link(found.location(),[#tag #num(r.element)])}else{r}
    }else{r}
  }
  {
    show figure:f=>if moving(f){pdf.artifact([#metadata(none)])}else{f}
    s("body")
    if has(s("appendix")){heading(numbering:none)[#if en{[Appendix]}else{[附录]}];s("appendix")}
    s("tables")
    s("figures")
  }
  for (k,tag) in (("contribution",if en{"Author contributions"}else{"作者贡献"}),
      ("data_availability",if en{"Data availability"}else{"数据可用性"}),
      ("conflict",if en{"Declaration of interest"}else{"利益冲突"})){
    if has(g(k)) and (named or k=="data_availability"){row([#strong(tag) #g(k)],size:10.5pt,pitch:17pt)}
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[#if en{[Acknowledgements]}else{[致谢]}];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    pagebreak(weak:true)
    block(sticky:true,row(if en{[References]}else{[参考文献]},size:12pt,font:zh-strong,weight:"bold"))
    let mapping(k)={
      let result=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{result.insert(parts.first(),parts.slice(1).join("="))}
      }
      result
    }
    let ov=mapping("reference_override")
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:11.7pt,spacing:11.7pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:11.7pt,entry-spacing:11.7pt)
      let entries=slots.bib_entries.enumerate().map(((i,e))=>{
        if ov.at(e.key,default:none)!=none{
          if e.label==none{e.insert("label",[\[#(i+1)\]])}
          e.insert("body",ov.at(e.key))
        }
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:11.7pt,entry-spacing:11.7pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:11.7pt,entry-spacing:11.7pt)}
  }
  [#metadata(none)#marker]
  if has(title-secondary) or has(s(if en{"abstract-zh"}else{"abstract-en"})){
    pagebreak(weak:true)
    heading-matter(english:not en,heading-title:title-secondary)
    note-list(english:not en)
  }
  if has(s("graphical-abstract")){
    pagebreak(weak:true)
    row([Graphical abstract],size:12pt,weight:"bold",font:latin-serif)
    {
      show figure.where(kind:image):f=>align(center,f.body)
      s("graphical-abstract")
    }
  }
  context{
    let before=query(marker).first().location()
    for f in query(selector(figure).before(before)).filter(moving){
      pagebreak(weak:true)
      [#metadata(f.location())#dest]
      let n=num(f)
      let tag=if f.kind==table{if en{[Table]}else{[表]}}else{if en{[Fig.]}else{[图]}}
      let label-text=[#tag #n#if f.caption!=none{h(.5em);f.caption.body}]
      let children=f.body.at("children",default:(f.body,))
      let trailing=children.len()==2 and children.first().func() in (image,table,grid,align) and children.last().func()==(context []).func()
      let core=if trailing{children.first()}else{f.body}
      let addon=if trailing{{
        set figure.caption(position:top)
        children.last()
      }}else{[]}
      let opposite=if f.kind==table{if en{[表]}else{[Table]}}else{if en{[图]}else{[Fig.]}}
      let second-title(x)={
        show block:z=>if z.body.func()!=align{[#opposite #n #z.body]}
        x
      }
      let notes-only(x)={
        show block:z=>if z.body.func()==align{z}
        x
      }
      if f.kind==table{
        block(sticky:true,width:100%,{
          row(label-text,size:10.5pt,pitch:16pt,where:center)
          row(second-title(addon),size:10.5pt,pitch:16pt,where:center)
        })
        block(width:100%,breakable:true,core)
        notes-only(addon)
      }else{
        align(center,core)
        row(label-text,size:10.5pt,pitch:16pt,where:center)
        row(second-title(addon),size:10.5pt,pitch:16pt,where:center)
        notes-only(addon)
      }
    }
  }

}
