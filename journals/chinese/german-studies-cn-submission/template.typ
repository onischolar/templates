#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none} else {block({[（续）];v(4pt)})},repeat-caption:true)
  let m(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[])
  let authors = if meta.is_blind {()} else {meta.authors}
  let german = m("abstract_language")=="de"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:27mm,right:27mm,top:24mm,bottom:24mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let line(c,face:zh-serif,size:11pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  line(meta.title,face:zh-strong,size:20pt,weight:"bold",below:14pt,sticky:true)
  if authors.len()>0{line(authors.map(a=>a.name).join("　"),face:zh-kai,size:13pt,pos:right,above:12pt,below:14pt,sticky:true)}
  let front(label,content)=if has(content){
    block(width:100%,above:2pt,below:2pt,{
      set text(font:zh-kai,size:11pt,top-edge:11pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      grid(columns:(6.5em,1fr),column-gutter:0pt,align:(left+top,left+top),text(font:zh-strong,weight:"bold",label),content)
    })
  }
  front([摘　要：],s("abstract"))
  if meta.keywords_list.len()>0{front([关键词：],meta.keywords_list.join("；"))}
  if authors.len()>0{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if has(m("author_bio")){front([作者简介：],m("author_bio"))}
    if units.len()>0{front([作者单位：],units.join("；"))}
    if has(m("funding")){front([基金项目：],m("funding"))}
    if has(m("contact")){front([通信信息：],m("contact"))}
    let mails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if mails.len()>0{front([电子邮箱：],mails.join("；"))}
  }
  if has(m("clc")){front([中图分类号：],m("clc"))}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len()-1,3)),ns.last())
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:13pt)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:10.5pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top,stroke:.35pt)
  show table.cell:set text(size:10pt)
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
  let manual=s("bib_manual")
  let bibliography=s("bibliography")
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  if has(bibliography) and (has(manual) or other-style){
    line([参考文献],weight:"bold",sticky:true)
    render-bib(bibliography,leading:5pt,entry-spacing:5pt)
  }
  if has(s("notes")){s("notes")}
  if authors.len()>0 and has(s("acknowledgements")){line([#strong[致谢：]#s("acknowledgements")])}
  if has(m("title_en")){line(m("title_en"),face:latin-serif,size:14pt,weight:"bold",sticky:true,above:10pt)}
  if has(s("abstract-en")){line([#strong[#if german{[Zusammenfassung:]}else{[Abstract:] }] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{line([#strong[#if german{[Schlüsselwörter:]}else{[Keywords:]}] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
}
