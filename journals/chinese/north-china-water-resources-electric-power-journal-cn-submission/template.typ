#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    if v!=""{v.split("｜").filter(s=>s!="")}else{a.affiliation_list.map(u=>u.name).filter(x=>x!="")}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{en-units.at(i,default:"")}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let base=(paper:"a4",margin:(left:20mm,right:14mm,top:25mm,bottom:20mm),header:none,numbering:"1",number-align:center+bottom)
  let front={
    if not blind{field([DOI: ],g("doi"),size:9pt,step:13pt,font:ens,head:ens)}
    if meta.title!=""{row(meta.title,size:20pt,step:29pt,font:zh-sans,w:"regular",centred:true,after:12pt)}
    if aa.len()>0{
      row(people(),size:14pt,step:19pt,font:fangsong,centred:true)
      if units.len()>0{row(affiliations(),size:10pt,step:15pt,centred:true)}
    }
    if has("abstract"){field([摘 要: ],slots.abstract,size:10.5pt,step:20.5pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("; "),size:10.5pt,step:20.5pt,head:zh)}
    let tags=(("classification",[中图分类号: ]),("document_code",[文献标识码: ]),("manuscript_no",[文章编号: ])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    v(7pt)
  }
  let details={
    if not blind{
      field([收稿日期/Received: ],g("received_date"),size:9pt,step:13pt,head:zh)
      field([修回日期/Revised: ],g("revised_date"),size:9pt,step:13pt,head:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([第一作者: ],bio,size:7.5pt,step:11pt,head:zh)
      field([通信作者: ],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.2pt,spacing:9.2pt,justify:true)
  set columns(gutter:22pt)
  set page(..base,columns:2)
  context {
    if measure(front,width:176mm).height < 175mm {
      place(top,scope:"parent",float:true,clearance:1pt,front)
      if not blind{place(bottom,scope:"parent",float:true,clearance:4pt,details)}
    }else{
      set page(..base,columns:1)
      front
      if not blind{details}
      set page(..base,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:7.5pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:7.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
  if has("appendix"){
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参 考 文 献],size:12pt,step:17pt,font:zh-sans,w:"bold",centred:true))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    if tr.len()>0 and bb.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt)}
      let translated=bb.map(e=>{
        let pair=tr.find(k=>k.first()==e.key)
        if e.lang=="zh" and pair!=none{e.insert("body",[#e.body [#text(pair.last(),font:ens)]])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:translated),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  set page(..base,columns:1)
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:16pt,step:21pt,font:latin-sans,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if pv("units_en")!=""{row(affiliations(en:true),size:7.5pt,step:11.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
}
