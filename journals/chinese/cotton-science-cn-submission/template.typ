#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let nonempty(x)=x not in ("",none,[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let links=authors.map(a=>a.affiliation_list).flatten()
  let units=links.map(a=>a.name).filter(nonempty).dedup()
  let english(u)={
    let entry=links.find(a=>a.name==u and nonempty(a.at("name_en",default:none)))
    if entry==none{none}else{entry.name_en}
  }
  let printed-author(a,en:false)={
    let name=if en{a.name_en}else{a.name}
    let nums=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and nums.len()>0{super(nums.join(", "))}#if a.at("corresponding",default:false){super("*")}]
  }
  let affiliations(en:false)=units.enumerate().filter(((i,u))=>not en or nonempty(english(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english(u)}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  let notes=()
  if nonempty(field("author_bio")){notes.push([第一作者简介：#field("author_bio")])}
  if nonempty(field("correspondence")){notes.push([通信作者：#field("correspondence")])}
  if nonempty(field("funding")){notes.push([基金项目：#field("funding")])}
  set footnote.entry(gap:5pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  row([#meta.title#if named and notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:16pt,weight:"bold",pos:center,sticky:true,below:10.5pt)
  if named and notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(authors.map(a=>printed-author(a)).join("，"),pos:center)}
  if units.len()>0{row([（#affiliations()）],size:9pt,pos:center,below:10.5pt)}
  if nonempty(slot("abstract")){row([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],below:10.5pt)}
  if nonempty(field("title_en")) or nonempty(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    {
      set text(font:latin-serif,lang:"en")
      if nonempty(field("title_en")){row(field("title_en"),font:latin-sans,size:12pt,weight:"bold",sticky:true)}
      let translated=authors.filter(a=>nonempty(a.at("name_en",default:none)))
      if translated.len()>0{row(translated.map(a=>printed-author(a,en:true)).join(", "),font:latin-serif)}
      if units.any(u=>nonempty(english(u))){row(emph([(#affiliations(en:true))]),font:latin-serif,size:9pt,below:10.5pt)}
      if nonempty(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:10.5pt)}
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  slot("body")
  if named and nonempty(slot("acknowledgements")) {
    row([致谢],weight:"bold",sticky:true,above:5.25pt)
    slot("acknowledgements")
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
  if nonempty(slot("appendix")) { render-appendix(slot("appendix")) }
  if nonempty(slot("bibliography")) or nonempty(slot("bib_manual")) {
    row([参考文献：],size:9pt,weight:"bold",sticky:true,above:5.25pt)
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
}
