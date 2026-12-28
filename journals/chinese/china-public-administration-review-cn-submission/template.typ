#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0{none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let part=meta.at("submission_part",default:"all")
  let authors=if meta.is_blind{()}else{meta.authors}
  let signed=not meta.is_blind and part!="manuscript"
  let mark(n)=if n<=50{numbering("①",n)}else{[(#n)]}
  set document(title:meta.title,author:if signed{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:27mm,right:27mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  let chinese-front()={
    front(meta.title,face:zh-serif,size:20pt,weight:"bold",pos:center,below:14pt,sticky:true)
    if has(s("abstract")){front([#strong[【摘　要】]#s("abstract")],face:zh-kai,size:10.5pt)}
    if meta.keywords_list.len()>0{front([#strong[【关键词】]#meta.keywords_list.join("；")],face:zh-kai,size:10.5pt,below:10pt)}
  }
  let info-present=authors.len()>0 or (signed and (has(m("funding")) or has(m("author_bio")) or has(m("contact")) or has(s("acknowledgements"))))
  let en-present=has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
  let review-present=signed and (has(m("recommended_reviewers")) or has(m("excluded_reviewers")))
  if part=="info" or (part=="all" and signed and info-present){
    front([稿件信息],face:zh-strong,size:14pt,weight:"bold",pos:center,sticky:true)
    front(meta.title,size:16pt,weight:"bold",pos:center,sticky:true)
    if signed{
      for a in authors{
        let u=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
        front([#strong[#a.name]#if u.len()>0{[　#u.join("；")]}#if has(a.at("email",default:"")){[　#a.email]}],size:11pt)
      }
      if has(m("author_bio")){front([作者简介：#m("author_bio")],size:11pt)}
      if has(m("contact")){front([通讯信息：#m("contact")],size:11pt)}
      if has(m("funding")){front([资助信息：#m("funding")],size:11pt)}
      if has(s("acknowledgements")){front([致谢：#s("acknowledgements")],size:11pt)}
    }
    if has(s("abstract")){front([#strong[摘要：]#s("abstract")],size:11pt)}
    if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt)}
    if part=="all"{pagebreak()}
  }
  if part in ("all","manuscript"){
    chinese-front()
    set heading(numbering:(..v)=>{
      let ns=v.pos()
      numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len()-1,3)),ns.last())
    })
    show heading:set text(font:zh-strong,size:11pt,weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set align(center)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(font:zh-strong,size:10.5pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:center+top)
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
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
    if has(s("notes")){s("notes")}
    let manual=s("bib_manual")
    if has(manual) or has(s("bibliography")){
      heading(numbering:none)[参考文献]
      set text(size:10pt)
      render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)
    }
  }
  if part=="english" or (part=="all" and en-present){
    if part=="all"{pagebreak()}
    front(m("title_en"),face:latin-sans,size:14pt,pos:center,sticky:true)
    if signed and authors.len()>0{
      let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if en.len()>0{front(en.join(", "),face:latin-serif,size:12pt,pos:center,sticky:true)}
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
      if units.len()>0{front([(#units.join("; "))],face:latin-serif,size:10pt,pos:center)}
    }
    if has(s("abstract-en")){front([#strong[Summary:] #s("abstract-en")],face:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{front([#strong[Key Words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
  }
  if part=="reviewers" or (part=="all" and review-present){
    if part=="all"{pagebreak()}
    front([审稿人推荐信息],face:zh-strong,size:14pt,weight:"bold",pos:center,sticky:true)
    front(meta.title,size:12pt,pos:center,sticky:true)
    if signed {
      if has(m("recommended_reviewers")){
        front([推荐审稿人],weight:"bold",sticky:true)
        for line in m("recommended_reviewers").split("\n").filter(has){front(line,size:11pt)}
      }
      if has(m("excluded_reviewers")){
        front([回避审稿人],weight:"bold",sticky:true)
        for line in m("excluded_reviewers").split("\n").filter(has){front(line,size:11pt)}
      }
    }
  }
}
