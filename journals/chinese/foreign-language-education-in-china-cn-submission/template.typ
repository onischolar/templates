#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let fs=10.5pt
  let lead=2.1pt
  // The official instructions prohibit author and grant information in ALL submitted files.
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1")
  set text(font:zh-serif,size:fs,top-edge:fs,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:fs,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:.2*size,spacing:.2*size,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:15pt,where:center)
  if has(get("subtitle")){row([——#get("subtitle")],size:12pt,where:center)}
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("title_en")){row(get("title_en"),size:15pt,face:latin-serif,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:fs,weight:"regular",top-edge:fs,bottom-edge:0pt)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt,bottom-edge:0pt)
  show heading.where(level:2):set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:4pt,below:4pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  slot("body")
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:fs,leading:lead,hanging-indent:2em)}
  }
  if has(slot("appendix")){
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
}
