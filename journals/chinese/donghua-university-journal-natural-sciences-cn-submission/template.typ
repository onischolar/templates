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
  let parts(u)=u.split("::")
  let orgs=units.map(u=>parts(u).first()).dedup()
  let departments(org)=units.filter(u=>parts(u).first()==org)
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let shared-group=rows.len()>0 and rows.all(r=>r==rows.first())
  let code(u)={
    let org=parts(u).first()
    let ds=departments(org)
    str(orgs.position(x=>x==org)+1)+if ds.len()>1 and not shared-group{numbering("a",ds.position(x=>x==u)+1)}else{""}
  }
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    if n!="" and not en and n.clusters().len()==2 and n.clusters().all(c=>c.match(regex("[一-龥]"))!=none){n=n.clusters().join("　　")}
    let ids=rows.at(i).map(code).dedup().join(",")
    if n!=""{[ #n#if ids!="" and not shared-group{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=orgs.enumerate().map(((i,o))=>{
      let ds=departments(o)
      let children=ds.enumerate().map(((j,u))=>{
        let value=if en{en-units.at(units.position(x=>x==u),default:"")}else{parts(u).at(1,default:"")}
        if value==""{[]}else if ds.len()>1 and not shared-group{[#numbering("a",j+1). #value]}else{[#value]}
      }).filter(x=>x!=[])
      if en and children.len()==0{[]}
      else{
        let title=if en{[]}else{[#o]}
        [#if orgs.len()>1{[#(i+1). ]}#title #children.join(if en{[; ]}else{[，]})]
      }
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
  let base=(paper:"a4",margin:(x:19mm,y:22mm),header:none,footer:none,numbering:none)
  let front={
    if meta.title!=""{row(meta.title,size:16pt,step:20.8pt,font:zh,w:"bold",centred:true,after:11pt)}
    if aa.len()>0{
      row(people(),size:10.5pt,step:13.65pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:13.65pt,centred:true)}
    }
    if has("abstract"){field([摘要：],slots.abstract,size:10.5pt,step:13.65pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:10.5pt,step:13.65pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标志码：]),).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:10.5pt,step:13.65pt)}
    if has("highlights"){
      show figure:set figure(numbering:none,supplement:none)
      align(center,slots.highlights)
    }
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:14pt,step:18.2pt,font:ens,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(emph(people(en:true)),size:10.5pt,step:13.65pt,font:ens,centred:true)}
    if pv("units_en")!=""{row(affiliations(en:true),size:10.5pt,step:13.65pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:10.5pt,step:13.65pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:10.5pt,step:13.65pt,font:ens,head:ens)}
    v(7pt)
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:9pt,step:12pt,head:zh)
      field([基金项目：],g("funding"),size:9pt,step:12pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:9pt,step:12pt,head:zh)
      field([通信作者：],g("correspondence"),size:9pt,step:12pt,head:zh)
    }
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.15pt,spacing:3.15pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()==1{str(a.last())+"."}else if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:zh)
  show heading.where(level:2):set text(size:10.5pt,font:zh,weight:"bold")
  show heading.where(level:3):set text(size:10.5pt,font:zh)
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10.5pt,step:13.65pt)}
  if slots.bibliography not in (none,[]){
    row([参考文献],size:10.5pt,step:15pt,font:zh,w:"bold",centred:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
        let translated=bb.map(e=>{
          let pair=tr.find(k=>k.first()==e.key)
          if e.lang=="zh" and pair!=none{e.insert("body",[#e.body#linebreak()#text(pair.last(),font:ens)])}
          e
        })
      body=slots.at("bib_manual", default: none)+oni-bib-default(mode:"grid",entries:translated)
    }
    render-bib(body,size:10pt,leading:3pt,entry-spacing:3pt)
  }
}
