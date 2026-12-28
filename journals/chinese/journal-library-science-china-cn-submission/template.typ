#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let g(k)=slots.at(k,default:[])
  let cn=zh-serif+latin-serif
  let sc=zh-sans+latin-serif
  let people=if meta.is_blind{()}else{meta.authors}
  let fields(label,value)=block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    [#strong(label)#value]
  })
  let title(body,size,font:sc,weight:"bold")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,font:font,size:size,weight:weight)
  }))
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set text(font:cn,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  title(meta.title,18pt)
  if people.len()>0{v(6pt);title(people.map(p=>box(p.name)).join([　]),11pt,font:cn,weight:"regular")}
  if g("abstract")!=[]{v(8pt);fields([摘要：],g("abstract"))}
  if meta.keywords_list.len()>0{fields([关键词：],meta.keywords_list.join("；"))}
  if get("clc")!=""{fields([分类号：],get("clc"))}
  if get("title_en")!=""{v(8pt);title(get("title_en"),14pt,font:latin-serif)}
  let names=people.map(p=>p.at("name_en",default:"")).filter(n=>n!="")
  if names.len()>0{v(4pt);title(names.map(n=>box(n)).join([　]),11pt,font:latin-serif,weight:"regular")}
  if g("abstract-en")!=[]{v(7pt);fields([Abstract: ],g("abstract-en"))}
  if meta.at("keywords_en_list",default:()).len()>0{fields([Keywords: ],meta.keywords_en_list.join("; "))}
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if ns.len()<=3{numbering("1.1",..ns)}
    else if ns.len()==4{numbering("（1）",ns.last())}
    else{numbering("①",ns.last())}
  })
  show heading:set text(font:sc,weight:"bold")
  show heading:set block(sticky:true,above:7pt,below:6pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:4):set text(font:cn,weight:"regular")
  set figure(gap:5pt)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:2.5pt,y:3pt),align:center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"（1）",number-align:right)
  slots.body
  if g("appendix")!=[]{render-appendix(g("appendix"))}
  if not meta.is_blind and (get("funding")!="" or g("acknowledgements")!=[]){
    heading(numbering:none)[致谢]
    if get("funding")!=""{fields([基金项目：],get("funding"))}
    if g("acknowledgements")!=[]{g("acknowledgements")}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
  if not meta.is_blind{
    if g("biography")!=[]{heading(numbering:none)[作者简介];g("biography")}
    if get("contributions")!=""{heading(numbering:none)[作者贡献声明];get("contributions")}
  }
  let statement=if meta.is_blind{get("anonymous_ai_declaration")}else{get("ai_declaration")}
  if statement!=""{heading(numbering:none)[AI使用声明];statement}
}
