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
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:22mm,top:26mm,bottom:22mm),columns:1,numbering:"1",number-align:right+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.5pt,spacing:8.5pt,justify:true)
  let metadata-rule=line(length:30%,stroke:0.4pt)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:3.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:22pt,font:zh-strong,bold:true,a:left,space:12pt,sticky:true)
    if filled(field("subtitle")){line([——#field("subtitle")],font:zh-strong,size:16pt,a:left,sticky:true)}
    line(author-names(),size:11pt,font:zh-sans,a:left,sticky:true)
    if units.len()>0{line(addresses(),size:10.5pt,a:left,sticky:true)}
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],font:zh-kai,size:11pt)}
    if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-serif,size:11pt)}
    let codes=()
    if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
    if filled(field("document_code")){codes.push([文献标志码：#field("document_code")])}
    if filled(field("doi")){codes.push([DOI：#field("doi")])}
    if codes.len()>0{line(codes.join(h(2em)),size:9pt)}
    if filled(field("article_number")){line([文章编号：#field("article_number")],size:9pt)}
  }
  let english-tail={
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:10pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10pt,bold:true,a:center,sticky:true)
    if units.any(u=>unit-en(u)!=none){line(emph(addresses(en:true)),font:latin-serif,size:10pt,a:center)}
    if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}

  }
  let first-marker(n)=[]
  let mark(n)=str(n)
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry: it=>if it.note.numbering==first-marker{metadata-rule;v(3pt);it}else{[]}
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()

  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("author_bio")){notes.push([作者简介：#field("author_bio")])}
    if filled(field("correspondence")){notes.push([联系方式：#field("correspondence")])}
  }
  let first-notes()={
    if notes.len()>0{
      footnote(numbering:first-marker,notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  first-notes()
  front
  english-tail
  let note-label(n)=label("ncjr-endnote-"+str(n))
  set footnote(numbering:mark)
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),mark(n)))
  }
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    let n=p.last()
    if p.len()==1{numbering("一、",n)}else if p.len()==2{numbering("（一）",n)}else if p.len()==3{numbering("1.",n)}else{numbering("（1）",n)}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:2em)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
  show heading:set block(sticky:true,above:8.5pt,below:8.5pt)
  show heading.where(level:1):set block(above:10pt,below:10pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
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
  slot("body")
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
  context {
    let notes=query(footnote).filter(f=>f.numbering==mark)
    if notes.len()>0{
      line([注释：],font:zh-strong,size:9pt,bold:true,sticky:true,a:left)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:8pt)
          set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:true)
          [#super(mark(n))#note-label(n) #f.body]
        })
      }
    }
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献：],font:zh-strong,size:9pt,bold:true,a:left,sticky:true)
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5.3pt)
  }
}
