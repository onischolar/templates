#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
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

  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.above{
      text(font:zh-strong,weight:"bold",p.captions)
      v(4pt)
      p.body
    }else{
      p.body
      if p.note!=none{p.note}
      text(font:zh-serif,weight:"regular",p.captions)
    }
    if p.above and p.note!=none{p.note}
    p.footnotes
  })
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
    if filled(n){[#n#if indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>0{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(x:20mm,top:22mm,bottom:22mm),columns:2,numbering:"1",number-align:right+top)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:3.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    let ident=()
    if filled(field("article_type")){ident.push([·#field("article_type")·])}
    if ident.len()>0{line(ident.join(h(2em)),size:8pt)}
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),size:14pt,font:zh-fangsong,a:center,sticky:true)
    if units.len()>0 {line([#addresses()],font:zh-fangsong,size:9pt,a:center,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[［摘　要］]#slot("abstract")],font:zh-fangsong,size:9pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[［关键词］]#meta.keywords_list.join("；")],font:zh-fangsong,size:9pt)}
    let codes=()
    if filled(field("clc")){codes.push([［中图分类号］#field("clc")])}
    if filled(field("document_code")){codes.push([［文献标识码］#field("document_code")])}
    if filled(field("article_number")){codes.push([［文章编号］#field("article_number")])}
    if filled(field("doi")){codes.push([DOI：#field("doi")])}
    if codes.len()>0{line(codes.join(h(2em)),size:9pt)}
  }
  let english-tail={
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:12pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line(emph(addresses(en:true)),font:latin-serif,size:8pt,a:center,sticky:true)}
    if filled(slot("abstract-en")){line([#strong[ABSTRACT: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{line([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}

  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()

  if filled(field("received")){notes.push([［收稿日期］#field("received")])}
  if filled(field("revised")){notes.push([［改回日期］#field("revised")])}
  if not meta.is_blind {
    if filled(field("funding")){notes.push([［基金项目］#field("funding")])}
    if filled(field("author_bio")){notes.push([［第一作者］#field("author_bio")])}
    if filled(field("correspondence")){notes.push([［通讯作者］#field("correspondence")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  let complete-front=front
  if filled(slot("body")){
    context {
      if oni-exceeds-page(complete-front,columns:1){
        page(columns:1)[#first-notes()#complete-front]
      }else{
        place(top,scope:"parent",float:true,complete-front)
        first-notes()
      }
    }
  }else{
    set page(columns:1)
    first-notes()
    complete-front
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading.where(level:2):set block(sticky:true,above:4pt,below:4pt)
  show heading.where(level:1):set block(sticky:true,above:5pt,below:5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading.where(level:3):set block(sticky:true,above:4pt,below:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.where(kind:image):set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set text(size:9pt)
  show figure.where(kind:table):set text(size:9pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let content-body=slot("body")
  let first=true
  for item in content-body.at("children",default:(content-body,)){
    if item.func()==heading and item.depth==1{
      if first and item.body in ([引言],[前言]){
        set heading(numbering:none)
        show heading:it=>[0 #it.body]
        item
      }else{item}
      first=false
    }else{item}
  }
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
  let entries=slots.bib_entries.sorted(key:e=>e.order)
  let foreign=entries.filter(e=>e.lang!="zh")
  let chinese=entries.filter(e=>e.lang=="zh")
  let en-manual=slot("references-en")
  let manual=slot("bib_manual")
  if slots.bib_entries.any(e=>e.label!=none){
    line([(References)],font:latin-serif,size:10.5pt,bold:true,a:center,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if filled(en-manual){en-manual}
    if filled(manual){manual}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4pt)
  }else{
  if foreign.len()>0 or filled(en-manual){
    line([(References)],font:latin-serif,size:10.5pt,bold:true,a:center,sticky:true)
    set text(font:latin-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if filled(en-manual){en-manual}
    if field("references_mode")!="complete" or not filled(en-manual){
      oni-bib-default(mode:"hanging",entries:foreign,leading:4pt)
    }
  }
  if chinese.len()>0 or filled(manual){
    line([(附中文参考文献)],font:zh-serif,size:10.5pt,bold:true,a:center,sticky:true)
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if filled(manual){manual}
    oni-bib-default(mode:"hanging",entries:chinese,leading:4pt)
  }
  }
  if filled(slot("notes")){line([(注释)],font:zh-serif,size:10.5pt,a:center,sticky:true);slot("notes")}
  if filled(field("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    context{
      if oni-exceeds-page(english-tail,columns:1){page(columns:1)[#english-tail]}
      else{place(bottom,scope:"parent",float:true,english-tail)}
    }
  }
}
