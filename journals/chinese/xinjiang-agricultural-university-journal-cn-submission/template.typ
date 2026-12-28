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
    let listed=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
    if listed.len()>0{listed}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let unit-info=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let old-en=pv("units_en").split("\n")
  let en-units=units.enumerate().map(((i,u))=>{let name=unit-info.filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:"")).filter(x=>x!="").at(0,default:"");if name!=""{name}else{old-en.at(i,default:"")}})
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{a.at("name_en",default:en-auth.at(i,default:""))}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    let mark=if str(i + 1)==pv("corresponding_author_no"){[\*]}else{[]}
    if n!=""{[#n#if ids!="" and units.len()>1{super(ids)}#super(mark)]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{en-units.at(i,default:"")}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:auto)=block(width:100%,below:if after==auto{step - size}else{after},{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let base=(paper:"a4",margin:20mm,header:none,numbering:"1",number-align:center+bottom)
  let front={
    if meta.title!=""{row(meta.title,size:18pt,step:26pt,font:zh-sans,w:"bold",centred:true,after:10pt)}
    if aa.len()>0{
      row(people(),size:12pt,step:22.1pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:12pt,step:22.1pt,centred:true)}
    }
    if has("abstract"){field([摘 要：],slots.abstract,size:12pt,step:22.1pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:12pt,step:22.1pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标志码：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(1.5em)),size:12pt,step:22.1pt)}
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:14pt,step:21pt,font:ens,w:"bold",centred:true)}
    if aa.any(a=>a.at("name_en",default:"")!="") or pv("authors_en")!=""{row(people(en:true),size:12pt,step:22.1pt,font:ens,centred:true)}
    if en-units.any(x=>x!=""){row(affiliations(en:true),size:12pt,step:22.1pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:12pt,step:22.1pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:12pt,step:22.1pt,font:ens,head:ens)}
    v(7pt)
  }
  let details={
    if not blind{
      field([收稿日期：],g("received_date"),size:9pt,step:14pt,head:zh)
      field([基金项目：],g("funding"),size:9pt,step:14pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:9pt,step:14pt,head:zh)
      field([\*通信作者：],g("correspondence"),size:9pt,step:14pt,head:zh)
    }
  }
  set text(font:zh,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.1pt,spacing:10.1pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh,weight:"bold")
  show heading.where(level:2):set text(size:12pt,font:zh,weight:"bold")
  show heading.where(level:3):set text(size:12pt,font:zh)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:7.5pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>block(width:100%,breakable:true,{
    if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
    show block:set block(breakable:true)
    f.body
  })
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    slots.bibliography
  }
}
