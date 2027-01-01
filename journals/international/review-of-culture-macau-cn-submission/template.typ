#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附件 " + str(ns.first()) }
      else { numbering("1.1", ..ns) }
    }, supplement: [])
    let part(run) = if run.len() > 0 { context {
      let letter = str(calc.max(1, counter(heading).get().first()))
      let num(n) = letter + "." + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading(numbering:none)[附件 1]
      counter(heading).update(1)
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
  show: oni-academic-defaults.with(quote-inset:(x:2em),continued: (i,last)=>if i>0 {block({[（續）];v(4pt)})},repeat-caption:true)
  let m(k)=meta.at(k,default:"")
  show: if m("document_kind")=="figure-captions"{it=>it}else{oni-figures}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let paper-serif=latin-text.slice(0,2)+("PMingLiU","Songti TC")+zh-serif
  let note-mark(n)=str(n)
  let note-label(n)=label("macao-rc-endnote-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:paper-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:note-mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-mark(n)))
  }
  let line(c,face:paper-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  let info={
    for a in authors{
      let e=a.at("name_en",default:"")
      line([#a.name#if has(e){[　#e]}],weight:"bold",sticky:true)
      for u in a.at("affiliation_list",default:()){if has(u.name){line(u.name)}}
      if has(a.at("email",default:"")){line(a.email,face:latin-serif)}
    }
    if has(m("author_bio")){line([作者簡介：#m("author_bio")])}
    if has(m("contact")){line([聯絡資訊：#m("contact")])}
  }
  let captions-source(doc)=if has(doc){
    show figure.where(kind:image):f=>context{
      let data=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      let title=if data==none{if f.caption==none{none}else{f.caption.body}}else{data.title}
      let note=if data==none{none}else{data.note}
      pdf.artifact([#metadata((n:n,title:title,note:note))<rc-caption>])
    }
    show figure.where(kind:table):none
    show image:none
    show table:none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(rect):none
    show footnote:none
    doc
  }
  if m("document_kind")=="figure-captions"{
    set figure(numbering:"1")
    pdf.artifact([#captions-source(s("body"))#captions-source(s("figures"))#captions-source(render-appendix(s("appendix")))])
    context{
      for a in query(<rc-caption>).map(e=>e.value){
        if a.title!=none{line([圖 #a.n　#a.title],size:12pt,sticky:true)}
        if a.note!=none{line(a.note,size:10.5pt)}
      }
    }
  }else if m("document_kind")=="author-info"{
    line([作者資料],size:16pt,weight:"bold",pos:center,sticky:true)
    line(meta.title,size:16pt,pos:center,sticky:true)
    if has(m("title_en")){line(m("title_en"),face:latin-serif,size:14pt,pos:center)}
    if not meta.is_blind{info}
  }else{
  line(meta.title,size:18pt,weight:"bold",pos:center,above:10pt,below:10pt,sticky:true)
  if has(m("subtitle")){line([——#m("subtitle")],size:14pt,pos:center,sticky:true)}
  if authors.len()>0{line(authors.map(a=>a.name).join("　"),size:12pt,pos:center,sticky:true)}
  if has(s("abstract")){line([#strong[摘　要　]#s("abstract")],size:12pt)}
  if meta.keywords_list.len()>0{line([#strong[關鍵詞　]#meta.keywords_list.join("；")],size:12pt,below:12pt)}
  if has(m("title_en")){line(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    let names=authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, ""))
    line(names.join(", "),face:latin-serif,size:12pt,pos:center)
  }
  if has(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],face:latin-serif,size:12pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:12pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","①")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表],numbering:"一")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(stroke:.5pt,align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind{
    if has(m("funding")){line([資助項目：#m("funding")],size:10.5pt)}
    if has(s("acknowledgements")){line(s("acknowledgements"),size:10.5pt)}
    if authors.len()>0{info}
  }
  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    if notes.len()>0 or has(manual) or has(s("notes")){
      line([註釋],face:zh-strong,size:12pt,weight:"bold",above:10pt,sticky:true)
      set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt,justify:false)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#str(n).#note-label(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
      if has(manual){manual}
    }
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    render-appendix(s("appendix"))
  }
  }
}
