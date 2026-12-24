#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let names=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let author(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in names).dedup()
      .map(u=>str(names.position(x=>x==u)+1))
    [#name#if names.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #if names.len()>1{[#(i+1). ]}#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:18mm,numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let abst(en:false)={
    let keys=("objective","methods","results","conclusion")
    let labels=if en{("Objective","Materials and methods","Results","Conclusion")}else{("目的","资料与方法","结果","结论")}
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong[#l　]#c]}
    }).filter(v=>v!=none)
    if parts.len()>0{parts.join()}else{s(if en{"abstract-en"}else{"abstract"})}
  }
  row(meta.title,size:16pt,pitch:23pt,font:zh-strong,weight:"bold",where:center)
  if named{
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:12pt,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:10.5pt)}
  }
  v(7pt)
  if has(abst()){row([#strong[摘要　]#abst()],size:10.5pt,pitch:16pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("title_en")) or has(abst(en:true)) or meta.keywords_en_list.len()>0{
    v(8pt)
    if has(g("title_en")){
      row(g("title_en"),size:14pt,pitch:20pt,font:latin-serif,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center)}
    if names.any(u=>has(en-unit(u))){
      row([(#units(en:true))],font:latin-serif,size:10.5pt,where:center)
    }
    if has(abst(en:true)){row([#strong[Abstract:] #abst(en:true)],font:latin-serif,size:10.5pt,pitch:16pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named{
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if has(g("funding")) or has(g("author_bio")) or has(g("correspondence")) or has(g("contact")) or has(g("patent")) or emails.len()>0{
      place(bottom,float:true,block(width:100%,{
        line(length:28%,stroke:.5pt)
        if has(g("funding")){row([基金项目：#g("funding")],size:9pt,pitch:14pt)}
        if has(g("author_bio")){row([第一作者简介：#g("author_bio")],size:9pt,pitch:14pt)}
        if has(g("correspondence")){row([通信作者：#g("correspondence")],size:9pt,pitch:14pt)}
        if has(g("contact")){row([联系方式：#g("contact")],size:9pt,pitch:14pt)}
        if has(g("patent")){row([专利号：#g("patent")],size:9pt,pitch:14pt)}
        if emails.len()>0{row([E-mail：#emails.join("；")],size:9pt,pitch:14pt)}
      }))
    }
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let mark=<lcr-end-image-start>
  let dest=<lcr-end-image-target>
  let moving(f)=f.kind==image
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and moving(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      if found!=none{link(found.location(),[图 #num(r.element)])}else{r}
    }else{r}
  }
  if has(g("ethics")){row([#strong[伦理审批：]#g("ethics")],size:10.5pt,pitch:16pt)}
  {
    show figure:f=>if moving(f){[]}else{f}
    s("body")
    if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],size:12pt,font:zh-strong,weight:"bold"))
    let mapping(k)={
      let result=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{result.insert(parts.first(),parts.slice(1).join("="))}
      }
      result
    }
    let ov=mapping("reference_override")
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:5pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5pt)
    }else{render-bib(slots.bibliography,size:10.5pt,leading:5pt)}
  }
  {
    show figure:f=>if moving(f){[]}else{f}
    s("tables")
    s("figures")
  }
  [#metadata(none)#mark]
  context{
    let before=query(mark).first().location()
    let deferred=query(selector(figure).before(before)).filter(moving)
    if deferred.len()>0{
      v(12pt)
      for f in deferred{
        [#metadata(f.location())#dest]
        let children=f.body.at("children",default:(f.body,))
        let trailing=children.len()==2 and children.first().func() in (image,grid,align) and children.last().func()==(context []).func()
        let core=if trailing{children.first()}else{f.body}
        let addon=if trailing{{set figure.caption(position:top);children.last()}}else{[]}
        {
          show grid:set block(breakable:false)
          block(width:100%,sticky:true,align(center,core))
        }
        if f.caption!=none{
          block(width:100%,align(center,[图 #num(f) #f.caption.body]))
        }
        {
          show block:z=>if z.body.func()!=align{align(center,[Figure #num(f) #z.body])}
          addon
        }
        {
          show block:z=>if z.body.func()==align{z}
          addon
        }
      }
    }
  }
}
