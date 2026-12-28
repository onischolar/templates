#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  // The author editor exposes the structured affiliation list.  Number and
  // deduplicate its true names; legacy explicitly supplied rows are fallback only.
  let unit-rows=pv("author_units").split("\n")
  let all-units=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let rows=aa.enumerate().map(((i,a))=>{
    let actual=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x not in ("",none)).dedup()
    let v=unit-rows.at(i,default:"")
    if actual.len()>0{actual}else if v!=""{v.split("｜").filter(s=>s!="").dedup()}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let legacy-units=unit-rows.map(v=>v.split("｜").filter(x=>x!="")).flatten().dedup()
  let translated(u,i)={
    let actual=all-units.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"") not in (none,""))
    if actual!=none{actual.name_en}else if legacy-units.len()==0{en-units.at(i,default:"")}else if u in legacy-units{en-units.at(legacy-units.position(x=>x==u),default:"")}else{""}
  }
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{let n=a.at("name_en",default:"");if n not in ("",none){n}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{translated(u,i)}else{u}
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
  let heads=context{
    let n=here().page()
    if n>1{
      let r=if calc.even(n) or aa.len()==0{[泥 沙 研 究]}else{[#aa.first().name#if aa.len()>1{[，等]}：#meta.title]}
      row(grid(columns:(1fr,6fr,1fr),align:(left,center,right),
        if g("issue_year")!=""{[#g("issue_year") 年]}else{[]},r,if g("issue")!=""{[第 #g("issue") 期]}else{[]}),size:9pt,step:13pt)
      move(dy:5.5pt,line(length:100%,stroke:.75pt))
    }
  }
  let base=(paper:"a4",margin:25mm,header:heads,header-ascent:6mm,numbering:none,
    footer:context align(right,text(counter(page).display("1"),size:9pt,font:ens)),footer-descent:5mm)
  let front={
    let side=((if g("volume")!=""{[第 #g("volume") 卷]}else{[]}),if g("issue")!=""{[第 #g("issue") 期]}else{[]}).join(h(5pt))
    let side-en=((if g("volume")!=""{[Vol. #g("volume")]}else{[]}),if g("issue")!=""{[No. #g("issue")]}else{[]}).join([, ])
    row(grid(columns:(1fr,2.7fr,1fr),align:(left,center,right),g("issue_date"),[泥 沙 研 究],side),size:9pt,step:15pt,font:zh-sans)
    row(grid(columns:(1fr,2.7fr,1fr),align:(left,center,right),g("issue_date_en"),[Journal of Sediment Research],side-en),size:9pt,step:15pt,font:ens)
    if pv("doi")!=""{v(9pt);field([DOI：],pv("doi"),size:9pt,step:14pt,head:ens)}
    v(17pt)
    if meta.title!=""{row(meta.title,size:16pt,step:25pt,font:zh-sans,w:"regular",centred:true,after:6pt)}
    if g("subtitle")!=""{row([——#g("subtitle")],size:14pt,step:21pt,font:zh,w:"bold",centred:true)}
    if aa.len()>0{
      row(people(),size:14pt,step:21pt,font:fangsong,centred:true)
      if units.len()>0{row(affiliations(),size:7.5pt,step:13pt,centred:true)}
    }
    pad(x:18pt,{
    if has("abstract"){field([摘要：],slots.abstract,size:9pt,step:13.5pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("manuscript_no",[文章编号：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    })
    v(7pt)
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:7.5pt,step:11pt,head:zh)
      let bio=if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:7.5pt,step:11pt,head:zh)
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh,weight:"regular")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  let caption-text(c)={
    if c.has("text"){c.text}else if c.has("children"){c.children.map(caption-text).join()}else if c.has("body"){caption-text(c.body)}else{""}
  }
  let c_en=g("captions_en").split("\n").map(line=>line.split("｜")).filter(v=>v.len()==2)
  show figure.caption:cap=>{
    cap
    let en=c_en.find(p=>p.first()==caption-text(cap.body))
    if en!=none{
      linebreak()
      text(font:ens,size:9pt)[#if cap.kind==table{[Table]}else{[Fig.]} #context cap.counter.display(cap.numbering) #en.last()]
    }
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f => {
   if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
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
  {
    let pieces=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
    let first=true
    let unlabeled=false
    for c in pieces{
      if first and c.func()==heading and c.depth==1{
        first=false
        if c.body in ([引言],[前言],[绪论],[Introduction]){unlabeled=true;{show heading: _=>[];labelled-heading(c,heading(c.body,numbering:none,outlined:false))}}else{c}
      }else if unlabeled and c.func()==heading{
        if c.depth==1{unlabeled=false;c}else{labelled-heading(c,heading(c.body,depth:c.depth,numbering:none))}
      }else{c}
    }
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block:true): set math.equation(numbering: n => "（" + num(n) + "）", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has("appendix"){ render-appendix(slots.appendix) }
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献：],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    render-bib(slots.bibliography,size:9pt,leading:5pt,entry-spacing:5pt)
  }
    if g("title_en")!=""{v(6pt);row([#g("title_en")],size:14pt,step:22pt,font:ens,w:"bold",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(emph(affiliations(en:true)),size:7.5pt,step:13pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
}
