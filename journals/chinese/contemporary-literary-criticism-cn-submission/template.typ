#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last) => if i == 0 { none } else { block({ [（续）]; v(4pt) }) },repeat-caption: true)
  let has(x) = x not in (none,"",[])
  let m(k) = meta.at(k,default: "")
  let s(k) = slots.at(k,default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let mark(n, small: false) = if n <= 50 { numbering("①",n) } else {
    let side = if small { 6.5pt } else { 10.5pt }
    let digits = if small { 4pt } else { 6.5pt }
    let shift = if small { -4.5pt } else { 1.5pt }
    box(width:side,height:side,baseline:shift,{
      circle(radius:side/2,stroke:.35pt,inset:0pt,
        align(center+horizon,text(size:digits,top-edge:"cap-height",bottom-edge:"baseline",str(n))))
    })
  }
  let note-target(n) = label("ddwt-endnote-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n=counter(footnote).at(f.location()).first()
    if n <= 50 { super(link(note-target(n),mark(n))) } else { link(note-target(n),mark(n,small:true)) }
  }
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  front(meta.title,size:20pt,weight:"bold",above:12pt,below:8pt,sticky:true)
  if has(m("subtitle")) { front([——#m("subtitle")],size:14pt,weight:"bold",pos:right,sticky:true) }
  if authors.len()>0 { front([◎ #authors.map(a=>a.name).join("　")],face:zh-kai,size:12pt,pos:right,below:12pt,sticky:true) }
  if has(s("abstract")) { front([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],face:zh-kai,size:11pt) }
  if meta.keywords_list.len()>0 { front([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:11pt,below:10pt) }
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    let patterns=("一", "（一）", "1.", "（1）")
    numbering(patterns.at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if authors.len()>0 and has(s("acknowledgements")){s("acknowledgements")}
  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    let bibliography=s("bibliography")
    let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
    let show-bib=has(bibliography) and (has(manual) or other-style)
    if notes.len()>0 or has(s("notes")) or show-bib {
      front([注释：],face:zh-strong,size:11pt,weight:"bold",above:10pt,sticky:true)
      set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt,justify:false)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        [#mark(n)#note-target(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
      if show-bib {parbreak();render-bib(bibliography,leading:5pt,entry-spacing:5pt)}
    }
  }
  if authors.len()>0 {
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()).flatten().dedup()
    if units.len()>0 {front([（作者单位：#units.join("；")）],face:zh-kai,size:10.5pt,above:8pt)}
    if has(m("funding")){front([基金项目：#m("funding")],face:zh-kai,size:10.5pt)}
    if has(m("author_bio")){front([作者简介：#m("author_bio")],face:zh-kai,size:10.5pt)}
    if has(m("contact")){front([联系方式：#m("contact")],face:zh-kai,size:10.5pt)}
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{front([电子邮箱：#emails.join("；")],face:zh-kai,size:10.5pt)}
  }
  if has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",above:8pt,sticky:true)}
  if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
}
