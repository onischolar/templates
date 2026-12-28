#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.caption
      v(4pt)
      p.body
    }else{
      p.body
      p.caption
    }
    if p.note!=none{align(left,text(font:zh-serif,size:7.5pt,p.note))}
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
  set page(paper:"a4",margin:25.4mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:7.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:center,space:21pt,sticky:true)
    if filled(field("subtitle")){line([——#field("subtitle")],font:zh-serif,size:14pt,a:center,space:0pt,sticky:true)}
    line(author-names(),size:12pt,font:zh-serif,a:center,sticky:true)
    if units.len()>0 {
      for (i,u) in units.enumerate(){line([#if units.len()>1{str(i+1)+". "}#u],font:zh-serif,size:10.5pt,a:center,space:0pt,sticky:true)}
    }
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[【摘要】]#slot("abstract")],font:zh-kai,size:10.5pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[【关键词】]#meta.keywords_list.join("；")],font:zh-kai,size:10.5pt)}
    let codes=()
    if filled(field("clc")){codes.push([【中图分类号】#field("clc")])}
    if filled(field("doi")){codes.push([DOI：#field("doi")])}
    if filled(field("document_code")){codes.push([【文献标识码】#field("document_code")])}
    if filled(field("article_number")){codes.push([【文章编号】#field("article_number")])}
    if codes.len()>0{line(codes.join(h(2em)),size:9pt)}


  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("funding")){notes.push([#text(font:zh-strong,weight:"bold")[【基金项目】]#field("funding")])}
    if filled(field("author_bio")){notes.push([#text(font:zh-strong,weight:"bold")[【作者简介】]#field("author_bio")])}
    if filled(field("correspondence")){notes.push([【联系方式】#field("correspondence")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:_=>[],text(size:9pt,notes.join(linebreak())))
      counter(footnote).update(0)
    }
  }
  first-notes()
  front
  let hnum(..ns)={
    let p=ns.pos()
    let n=p.last()
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  show heading.where(level:2):set par(first-line-indent:(amount:2em,all:true))
  show heading.where(level:1):set block(sticky:true,above:9pt,below:9pt)
  show heading.where(level:2):set block(sticky:true,above:7.5pt,below:7.5pt)
  show heading.where(level:3):set block(sticky:true,above:7.5pt,below:7.5pt)
  show heading.where(level:4):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#it.body#h(.5em)
  ]
  show heading.where(level:5):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#it.body#h(.5em)
  ]
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif)
  show figure.where(kind:image):set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set text(size:10.5pt)
  show figure.where(kind:table):set text(size:10.5pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  oni-run-in-headings(slot("body"))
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
    line([参考文献],font:zh-strong,bold:true,a:center,space:9pt,sticky:true)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }

  if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:10.5pt,bold:true,a:center,space:10pt,sticky:true)}
  line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if units.any(u=>unit-en(u)!=none){line(addresses(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)}
  if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if filled(field("innovation")){line([#strong[价值与创新：]#field("innovation")],size:10.5pt)}
}
