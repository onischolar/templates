#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}] }
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:4.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:18pt,font:zh-serif,bold:true,a:center,space:8pt,sticky:true)
    line(author-names(),size:12pt,a:center,sticky:true)
    if units.len()>0 {line([（#addresses()）],size:9pt,a:center,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],size:9pt)}
    if meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt)}
    if filled(field("clc")) or filled(field("document_code")){line([#if filled(field("clc")){[中图分类号：#field("clc")];h(2em)}#if filled(field("document_code")){[文献标识码：#field("document_code")]}],size:9pt)}
  }
  front
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("received")) or filled(field("revised")){notes.push([#if filled(field("received")){[收稿日期：#field("received")]}#if filled(field("revised")){[；修订日期：#field("revised")]}])}
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("funding_en")){notes.push(text(font:latin-serif,[Supported by #field("funding_en")]))}

  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:7pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line(text(style:"italic",[( #addresses(en:true) )]),font:latin-serif,size:9pt,a:center,sticky:true)}
    if not meta.is_blind and filled(field("correspondence_en")){line([*Corresponding Authors*, E-mail: #field("correspondence_en")],font:latin-serif,size:8pt,a:center)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  set page(columns:2) if filled(slot("body")) and (filled(slot("abstract")) or filled(slot("abstract-en")))
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show heading:set block(sticky:true,above:4.5pt,below:4.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(left)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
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
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  if filled(slot("appendix")){ render-appendix(slot("appendix")) }
  set page(columns:1) if filled(slot("bibliography")) or filled(slot("bib_manual")) or (not meta.is_blind and (filled(field("author_bio")) or filled(slot("author-bio"))))
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
  if not meta.is_blind {
    if filled(field("author_bio")){line(field("author_bio"),size:9pt)}
    if filled(field("correspondence")){line(field("correspondence"),size:9pt)}
    if filled(slot("author-bio")){slot("author-bio")}
  }
}
