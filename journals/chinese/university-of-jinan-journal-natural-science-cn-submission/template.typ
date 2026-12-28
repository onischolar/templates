#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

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
    let current=a.affiliation_list.map(u=>u.name).filter(v=>v!="").dedup()
    if current.len()>0{current}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let allunits=aa.map(a=>a.affiliation_list).flatten()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{let match=allunits.find(a=>a.name==u and a.at("name_en",default:"")!="");if match!=none{match.name_en}else{en-units.at(i,default:"")}}else{u}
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
  let base=(paper:"a4",margin:(x:20mm,top:32mm,bottom:20mm),footer:none,numbering:none)
  let heads=context{
    let p=here().page()
    let vol=g("volume")
    let issue=g("issue")
    let short=if g("short_title")!=""{g("short_title")}else{meta.title}
    move(dy:if p==1{13.8pt}else{0pt},{
    if p==1{
      row(grid(columns:(1fr,2.8fr,1fr),align:(left,center,right),
        if vol!="" or issue!=""{[第 #vol 卷 第 #issue 期]}else{[]},[济南大学学报（自然科学版）],
        if vol!="" or issue!=""{[Vol. #vol No. #issue]}else{[]}),size:9pt,step:11pt)
      row(grid(columns:(1fr,2.8fr,1fr),align:(left,center,right),g("issue_date"),[Journal of University of Jinan (Science and Technology)],g("issue_date_en")),size:8.5pt,step:11pt)
    }else if calc.even(p){
      row(grid(columns:(1fr,2.8fr,1fr),align:(left,center,right),str(p),[济南大学学报（自然科学版）],if vol!=""{[第 #vol 卷]}else{[]}),size:9pt,step:11pt)
    }else{
      let caption=if aa.len()>1{[#aa.first().name，等：#short]}else if aa.len()==1{[#aa.first().name：#short]}else{short}
      row(grid(columns:(1fr,3.5fr,1fr),align:(left,center,right),if issue!=""{[第 #issue 期]}else{[]},caption,str(p)),size:9pt,step:11pt)
    }
    v(4pt)
    line(length:100%,stroke:.45pt)
    })
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:7.5pt,step:11.5pt,font:zh)
      field([修回日期：],g("revised_date"),size:7.5pt,step:11.5pt,font:zh)
      field([网络出版日期：],g("online_date"),size:7.5pt,step:11.5pt,font:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11.5pt,font:zh)
      field([作者简介：],if has("biography"){slots.biography}else{g("first_author")},size:7.5pt,step:11.5pt,font:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11.5pt,font:zh)
      field([联系方式：],g("contact"),size:7.5pt,step:11.5pt)
    }
  }
  let english={
    if g("title_en")!=""{v(8pt);row(g("title_en"),size:14pt,step:19pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(emph(people(en:true)),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:9pt,step:13pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:14pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),size:9pt,step:14pt,font:ens,head:ens)}
  }
  let front={
    v(6pt)
    if not blind and g("manuscript_no")!=""{field([文章编号：],g("manuscript_no"),size:9pt,step:14pt)}
    if meta.title!=""{row(meta.title,size:22pt,step:27pt,font:zh-sans,w:"bold",centred:true,after:6pt)}
    if aa.len()>0{
      row(people(),size:12pt,step:16pt,font:(..latin-serif,..zh-kai),centred:true)
      if units.len()>0{row(affiliations(),size:9pt,step:13pt,font:zh,centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:9pt,step:13.5pt,font:fangsong)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,font:fangsong)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标志码：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.8em)),size:9pt,step:13.5pt)}
    if not blind{field([DOI：],g("doi"),size:9pt,step:13.5pt)}
    if not blind{field([开放科学识别码（OSID）：],g("osid"),size:9pt,step:13.5pt)
      if has("highlights"){show figure:set figure(numbering:none,supplement:none);slots.highlights}}
    english
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set columns(gutter:21.2pt)
  set page(..base,header:heads,header-ascent:9.65mm,columns:2)
  context{
    if measure(front,width:170mm).height < 155mm{
      place(top,scope:"parent",float:true,clearance:0pt,front)
      if not blind{place(bottom,scope:"parent",float:true,clearance:4pt,details)}
    }else{
      set page(..base,header:heads,header-ascent:9.65mm,columns:1)
      front
      if not blind{details}
      set page(..base,header:heads,header-ascent:9.65mm,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    a.map(str).join(".")
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:zh)
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:9pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  {
    show link: it=>if repr(it.dest).starts-with("<oni-ref-"){highlight(fill:yellow,it)}else{it}
    slots.body
  }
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:15pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    slots.bibliography
  }
}
