#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.above {p.caption; p.body} else {p.body; p.caption}
    if p.note != none {p.note}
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
  set document(title:meta.title,author:authors.map(a=>a.name))
  show footnote.entry:_=>[]
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:9.5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(meta.title,size:10.5pt,font:zh-serif,bold:true,a:center,space:12pt,sticky:true)
    line(author-names(),size:10.5pt,a:center,sticky:true)
    if units.len()>0 {
      for (i,u) in units.enumerate(){line([#str(i+1) #u],size:10.5pt,a:center,space:2pt,sticky:true)}
    }
    if filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#slot("abstract")],size:10.5pt)}
    if meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
    if filled(field("clc")){line([中图分类号：#field("clc")],size:10.5pt)}
    if not meta.is_blind and filled(field("funding")){line([[基金项目] #field("funding")],size:10.5pt)}
  }
  front
  let note-label(n)=label("llts-note-"+str(n))
  let note-number(n)=numbering("①",n)
  set footnote(numbering:note-number)
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-number(n)))
  }
  let hnum(..args)={
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:9.5pt,spacing:9.5pt)
  show heading:set block(sticky:true,above:9.5pt,below:9.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){render-appendix(slot("appendix"))}
  context {
    let notes=query(footnote)
    if notes.len()>0 or filled(slot("notes")){
      line([注释],font:zh-strong,bold:true,a:left,sticky:true)
      for n in notes {
        let i=counter(footnote).at(n.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.5em,leading:9.5pt,spacing:9.5pt)
          [#note-number(i)#note-label(i)#h(.4em)#n.body]
        })
      }
      if filled(slot("notes")){slot("notes")}
    }
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:left,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:9.5pt)
  } 
  if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,space:7pt,sticky:true)}
  line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if not meta.is_blind {
    if filled(field("author_bio")){line([作者简介：#field("author_bio")],size:10.5pt)}
    if filled(field("innovation")){line([创新点：#field("innovation")],size:10.5pt)}
    if filled(field("correspondence")){line([联系方式：#field("correspondence")],size:10.5pt)}
  }
}
