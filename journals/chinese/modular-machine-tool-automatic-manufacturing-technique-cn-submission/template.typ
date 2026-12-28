#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.captions
      v(4pt)
      p.body
    }else{
      p.body
      if p.note!=none{p.note}
      p.captions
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
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:27mm,bottom:22mm),columns:2,numbering:"1",number-align:right+top)
  set columns(gutter:5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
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
    if filled(field("article_number")){ident.push([文章编号：#field("article_number")])}
    if ident.len()>0{line(ident.join(h(2em)),size:8pt)}
    line(meta.title,size:22pt,font:zh-serif,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),size:12pt,font:zh-kai,a:center,sticky:true)
    if units.len()>0 {line([( #addresses() )],font:zh-fangsong,size:10.5pt,a:center,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],font:zh-kai,size:10.5pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:10.5pt)}
    let codes=()
    if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
    if filled(field("document_code")){codes.push([文献标志码：#field("document_code")])}
    if filled(field("doi")){codes.push([DOI：#field("doi")])}
    if codes.len()>0{line(codes.join(h(2em)),size:9pt)}
  }
  let english-tail={
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:11.5pt,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line([( #addresses(en:true) )],font:latin-serif,size:10pt,a:center,sticky:true)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}

  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()

  if filled(field("received")){notes.push([收稿日期：#field("received")])}
  if filled(field("revised")){notes.push([修回日期：#field("revised")])}
  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}

  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  let complete-front={front;english-tail}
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
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading.where(level:2):set block(sticky:true,above:4.5pt,below:4.5pt)
  show heading.where(level:1):set block(sticky:true,above:5pt,below:5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-strong,size:9.25pt,weight:"regular")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(sticky:true,above:4pt,below:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.where(kind:image):set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set text(size:9pt)
  show figure.where(kind:table):set text(size:9pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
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
  if filled(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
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
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([[参考文献]],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5.3pt)
  }
  if not meta.is_blind{
    if filled(field("author_bio")){line([作者简介：#field("author_bio")],size:9pt)}
    if filled(field("correspondence")){line([通信作者：#field("correspondence")],size:9pt)}
  }
}
