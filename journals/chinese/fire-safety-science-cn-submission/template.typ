#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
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
    [#name#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #[#(i+1). ]#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:20mm,top:22mm,bottom:22mm),columns:2,numbering:"1",number-align:top+right)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,inset:(x:7mm),{
    if has(g("article_no")){row([文章编号：#g("article_no")],size:10.5pt,pitch:16pt)}
    row(meta.title,size:20pt,pitch:29pt,font:zh-strong,weight:"bold",where:center)
    v(6pt)
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:12pt,pitch:18pt,font:zh-serif,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:9pt,pitch:15.7pt,font:zh-kai)}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],size:9pt,pitch:15.7pt,font:zh-serif)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:15.7pt,font:zh-serif)}
    if has(g("classification")) or has(g("document_code")) or has(g("doi")){
      row([#if has(g("classification")){[中图分类号：#g("classification")　]}
      #if has(g("document_code")){[文献标志码：#g("document_code")　]}
      #if has(g("doi")){[DOI: #g("doi")]}],size:9pt,pitch:15.7pt,font:zh-serif)
    }

  })
  let notes=if named and ("received","revised","funding","author_bio","correspondence").any(k=>has(g(k))){
    block(width:100%,{
      line(length:30%,stroke:.5pt)
      for (k,label) in (("funding","基金项目"),("author_bio","第一作者简介"),("correspondence","通信作者简介"),("received","收稿日期"),("revised","修改日期")){
        if has(g(k)){row([#label：#g(k)],size:9pt,pitch:14pt)}
      }
    })
  }else{[]}
  context{
    if query(footnote).len()>0 or measure(front,width:481.9pt).height+measure(notes,width:481.9pt).height>620pt{
      set page(columns:1)
      if has(notes){place(bottom,float:true,clearance:12pt,notes)}
      front
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has(notes){place(bottom,scope:"parent",float:true,clearance:12pt,notes)}
    }
  }
  v(9pt)
  let first=s("body").at("children",default:(s("body"),)).find(x=>x.func()==heading and x.depth==1)
  let offset=if first!=none and first.body in ([引言],[前言],[绪论],[Introduction]){1}else{0}
  set heading(numbering:(..nums)=>[#numbering("1.1.1.",nums.pos().first()-offset,..nums.pos().slice(1))#h(.6em)],supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:12pt)
  show heading:set block(sticky:true,above:8.7pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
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
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:5.5pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:5.5pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:5.5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(width:210mm,height:285mm,margin:(x:20mm,top:22mm,bottom:22mm),columns:1,numbering:"1",number-align:top+right)
    if has(g("title_en")){row(g("title_en"),size:14pt,pitch:20pt,font:latin-serif,where:center,weight:"bold")}
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:12pt,pitch:18pt,where:center)}
    if names.any(u=>has(en-unit(u))){row([(#units(en:true))],font:latin-serif,size:9pt,pitch:15pt,where:center)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10pt,pitch:16pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt,pitch:16pt)}
    if named and has(g("funding_en")){
      place(bottom,float:true,block(width:100%,{
        line(length:35%,stroke:.5pt)
        row([Fund program: #g("funding_en")],font:latin-serif,size:9pt,pitch:14pt)
      }))
    }
  }

}
