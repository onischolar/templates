#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doctor=g("degree")=="doctor"
  let degree=if doctor{[博士]}else{[硕士]}
  let title=g("title")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(n=>n!="")}
  let paper=(paper:"a4",margin:30mm)
  set document(title:title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  show: oni-figures.with(translated:if doctor{(image:[Fig.],table:[Table])}else{(:)},layout:p=>{
    if p.above{
      block(sticky:true,p.captions)
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let centered(c,fs:18pt,font:zh-sans,below:0pt)=block(width:100%,sticky:true,below:below,{
    set text(font:font,size:fs,weight:"bold")
    set par(first-line-indent:0pt,leading:fs/4,spacing:0pt,justify:false)
    align(center,c)
  })
  if not meta.is_blind{
    if g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
    if g("english_title_pdf")!=""{oni-embed-pdf-pages(g("english_title_pdf"),pages:(1,))}
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    if g("copyright_pdf")!=""{oni-embed-pdf-pages(g("copyright_pdf"),pages:(1,))}
  }
  let header=block(width:100%,{
    set text(font:zh-kai,size:14pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(center,[武汉科技大学#degree#text("学位论文")])
  })
  let footer(style)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(style)))
  set page(..paper,header:header,footer:footer("I"),numbering:"I")
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:it=>{
    let l=it.level
    let fs=(18pt,15pt,14pt,14pt).at(l - 1,default:14pt)
    let lead=fs/4
    let gap=if l==1{fs+lead}else if l==2{lead+fs/2}else if l==3{lead+fs/4}else{lead}
    set text(font:if l<=3{zh-sans}else{zh-serif},size:fs,weight:if l<=3{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    block(width:100%,above:gap,below:gap,sticky:true,
      if l==1{align(center,it)}else{it})
  }
  if has("abstract"){
    heading([摘要],numbering:none)
    s("abstract")
    if meta.keywords_list.len()>0{
      block(above:12pt,{
        set par(first-line-indent:0pt)
        [#strong[关键词：]#meta.keywords_list.join("；")]
      })
    }
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    heading([Abstract],numbering:none)
    {
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        block(above:12pt,{
          set par(first-line-indent:0pt)
          [#strong[Keywords: ]#meta.keywords_en_list.join("; ")]
        })
      }
    }
    pagebreak(weak:true)
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let body-headings=nodes(slots.body).any(x=>x.func()==heading)
  if body-headings{
    centered([目　录],below:16pt)
    {
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  if has("symbols"){
    heading([符号、单位、术语、缩略词说明],numbering:none)
    s("symbols")
    pagebreak(weak:true)
  }
  let front=has("abstract") or has("abstract-en") or body-headings or has("symbols") or (not meta.is_blind and (g("cover_pdf")!="" or g("english_title_pdf")!="" or g("statement_pdf")!="" or g("copyright_pdf")!=""))
  if front{
    set page(..paper,header:none,footer:none,numbering:none)
    pagebreak(to:"odd",weak:true)
  }
  counter(page).update(1)
  counter(heading).update(0)
  set page(..paper,header:header,footer:footer("1"),numbering:"1")
  if not front{centered(title,below:12pt)}
  show heading.where(level:1):set heading(supplement:[章])
  let by-chapter(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
  set figure(numbering:by-chapter,gap:9pt)
  show figure:set block(above:15pt,below:15pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1-1",calc.max(1,counter(heading).get().first()),n))],supplement:[式])
  show math.equation.where(block:true):set block(above:15pt,below:15pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show heading.where(level:1):it=>{
    if it.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  slots.body
  if has("acknowledgements") and not meta.is_blind{
    pagebreak(weak:true)
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{
      if has("bib_manual"){s("bib_manual")}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:3pt,entry-spacing:3pt)
    }else if has("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt)
    }else if has("bib_manual"){s("bib_manual")}
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..a)=>if a.pos().len()==1{[附录 #numbering("A",a.pos().first())]}else{numbering("A.1",..a.pos())})
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A-1",calc.max(1,counter(heading).get().first()),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("publications") and not meta.is_blind{
    pagebreak(weak:true)
    heading([攻读学位期间的学术成果与科研项目],numbering:none)
    s("publications")
  }
}
