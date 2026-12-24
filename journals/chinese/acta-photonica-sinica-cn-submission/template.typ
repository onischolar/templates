#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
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
  set page(width:612.28pt,height:858.90pt,margin:(x:65.6pt,top:82pt,bottom:65pt),
    numbering:if has(g("article_number")){(..ns)=>[#g("article_number")⁃#ns.pos().first()]}else{"1"},number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:9.71pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.18pt,spacing:6.18pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:19.42pt,pitch:26.35pt,font:zh-serif,where:center)
  if named{
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:12.95pt,pitch:18pt,font:zh-kai,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:8.32pt,pitch:15.1pt)}
  }
  v(7pt)
  block(inset:(left:21pt,right:21pt),{
    if has(s("abstract")){
      row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9.25pt,pitch:15.4pt,font:zh-kai)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9.25pt,pitch:15.4pt,font:zh-kai)
    }
    if ("classification","document_code","doi").any(k=>has(g(k))){
      row([
        #if has(g("classification")){[中图分类号：#g("classification")　]}
        #if has(g("document_code")){[文献标识码：#g("document_code")　]}
        #if has(g("doi")){[doi: #g("doi")]}
      ],size:9.25pt,pitch:15.4pt)
    }
  })
  if named{
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if has(g("funding")) or has(g("author_bio")) or has(g("correspondence")) or has(g("advisor_bio")) or has(g("received")) or has(g("accepted")) or emails.len()>0{
      place(bottom,float:true,block(width:100%,{
        line(length:28%,stroke:.5pt)
        if has(g("funding")){row([基金项目：#g("funding")],size:7.4pt,pitch:10.6pt)}
        if has(g("author_bio")){row([第一作者：#g("author_bio")],size:7.4pt,pitch:10.6pt)}
        if has(g("correspondence")){row([通讯作者：#g("correspondence")],size:7.4pt,pitch:10.6pt)}
        if has(g("advisor_bio")){row([导师：#g("advisor_bio")],size:7.4pt,pitch:10.6pt)}
        if emails.len()>0{row([E-mail：#emails.join("；")],size:7.4pt,pitch:10.6pt)}
        if has(g("received")) or has(g("accepted")){
          row([#if has(g("received")){[收稿日期：#g("received")；]}
          #if has(g("accepted")){[录用日期：#g("accepted")]}],size:7.4pt,pitch:10.6pt)
        }
      }))
    }
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",nums.pos().first()-1,..nums.pos().slice(1))#h(1em)],supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:12.95pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:9.71pt)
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
  show figure.caption:set text(size:8.32pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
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
    let tr=mapping("translated_refs")
    set text(size:8.32pt)
    set par(first-line-indent:0pt,leading:4.48pt,spacing:4.48pt)
    if slots.bib_entries.len()>0 and (ov.len()>0 or tr.len()>0){
      render-bib(slots.at("bib_manual",default:none),size:8.32pt,leading:4.48pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        if tr.keys().contains(e.key) and has(tr.at(e.key)){c=[#text(font:latin-serif,tr.at(e.key))#linebreak()#c]}
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:8.32pt,leading:4.48pt)
    }else{render-bib(slots.bibliography,size:8.32pt,leading:4.48pt)}
  }
  {
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if has(g("title_en")) or ea.len()>0 or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or ("ocis","cstr","funding_en").any(k=>has(g(k))){
      v(12pt)
      block(sticky:true,{
        if has(g("title_en")){
          row(g("title_en"),size:12.95pt,pitch:17.2pt,font:latin-serif,weight:"bold",where:center)
        }
        if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:9.71pt,pitch:15.4pt,where:center)}
        if names.any(u=>has(en-unit(u))){
          row([(#units(en:true))],font:latin-serif,size:8.32pt,pitch:13pt,where:center)
        }
      })
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9.25pt,pitch:15.4pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9.25pt,pitch:15.4pt)}
      if has(g("ocis")){row([#strong[OCIS Codes:] #g("ocis")],font:latin-serif,size:9.25pt,pitch:15.4pt)}
      if has(g("cstr")){row([#strong[CSTR:] #g("cstr")],font:latin-serif,size:9.25pt,pitch:15.4pt)}
      if named and has(g("funding_en")){
        place(bottom,float:true,clearance:12pt,block(width:100%,{
          line(length:30%,stroke:.4pt)
          row([#strong[Foundation item:] #g("funding_en")],font:latin-serif,size:7.4pt,pitch:11.2pt)
        }))
      }
    }
  }
}
