#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（续）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let face=if en{latin-serif}else{zh-serif}
  let body-size=if en{11pt}else{10.5pt}
  let short=m("short_title")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:176mm,height:250mm,margin:(inside:27.4mm,outside:18.6mm,top:28.3mm,bottom:18.7mm),header:context{
    let n=counter(page).get().first()
    if n>1{
      set text(font:face,size:7.5pt)
      set par(first-line-indent:0pt,justify:false)
      let journal=if en{[Studies in Logic]}else{[逻辑学研究]}
      let name=if has(short){short}else{journal}
      let middle=if calc.odd(n){name}else{journal}
      grid(columns:(1fr,auto,1fr),
        if calc.even(n){str(n)}else{[]},
        align(center,middle),
        if calc.odd(n){align(right,str(n))}else{[]})
      line(length:100%,stroke:.35pt)
    }
  })
  set text(font:face,size:body-size,lang:if en{"en"}else{"zh"},top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:16.1pt - body-size,spacing:16.1pt - body-size,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35mm,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(font:face,size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,font:face,size:body-size,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:5pt,spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  let author-notes=()
  for a in authors{
    let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
    let details=(units.join(if en{"; "}else{"；"}),a.at("email",default:"")).filter(has)
    if details.len()>0{author-notes.push([#a.name #h(.8em)#details.join(if en{"; "}else{"；"})])}
  }
  if not meta.is_blind{
    if has(m("funding")){author-notes.push([#strong(if en{[Funding: ]}else{[基金项目：]})#m("funding")])}
    if has(m("contact")){author-notes.push([#strong(if en{[Contact: ]}else{[通信信息：]})#m("contact")])}
    if has(m("author_bio")){author-notes.push(m("author_bio"))}
    if has(s("acknowledgements")){author-notes.push(s("acknowledgements"))}
  }
  row(meta.title,size:18pt,pos:center,above:12pt,below:10pt,sticky:true)
  if has(m("subtitle")){row([#if not en{[——]}#m("subtitle")],size:17pt,pos:center,sticky:true)}
  if authors.len()>0{
    row([#authors.map(a=>a.name).join(if en{", "}else{"　"})#if author-notes.len()>0{footnote(author-notes.join(parbreak()),numbering:_=>[])}],font:if en{latin-serif}else{zh-kai},size:12pt,pos:center,below:12pt,sticky:true)
    if author-notes.len()>0{counter(footnote).update(0)}
  }
  if has(s("abstract")){
    pad(x:5mm,row([#text(weight:"bold",font:if en{latin-serif}else{zh-strong})[#if en{[Abstract. ]}else{[摘 要：]}]#s("abstract")],size:9pt,above:8pt,below:5pt))
  }
  if not en and meta.keywords_list.len()>0{pad(x:5mm,row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt))}
  if not en{
    let codes=()
    if has(m("clc")){codes.push([#strong[中图分类号：]#m("clc")])}
    if has(m("document_code")){codes.push([#strong[文献标识码：]#m("document_code")])}
    if codes.len()>0{pad(x:5mm,row(codes.join(h(2em)),size:9pt,below:12pt))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:if en{[. ]}else{h(.5em)})
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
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
          if ns.len() == 1 { (if en {"Appendix "} else {"附录 "})+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:if en {[Appendix]} else {[附录]})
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
          heading(numbering:none)[#if en {[Appendix A]} else {[附录 A]}]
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
  if has(s("bibliography")){
    row(if en{[References]}else{[参考文献]},font:if en{latin-serif}else{zh-strong},weight:"bold",size:11pt,above:10pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:2em)
  }
  if not en and (has(m("title_en")) or has(s("abstract-en"))){
    pagebreak(weak:true)
    row(m("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0{row(names.join(", "),font:latin-serif,size:12pt,pos:center,sticky:true)}
    if has(s("abstract-en")){
      row([Abstract],font:latin-serif,weight:"bold",pos:center,sticky:true)
      row(s("abstract-en"),font:latin-serif,size:10.5pt,indent:2em)
    }
    let info=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if info.len()>0{row(info.join("; "),font:latin-serif,size:9pt)}
  }
  if en and (has(m("chinese_title")) or has(m("chinese_abstract"))){
    pagebreak(weak:true)
    row(m("chinese_title"),font:zh-serif,size:16pt,pos:center,sticky:true)
    if authors.len()>0 and has(m("chinese_authors")){row(m("chinese_authors"),font:zh-kai,size:12pt,pos:center,sticky:true)}
    if has(m("chinese_abstract")){
      row([摘　要],font:zh-strong,weight:"bold",pos:center,sticky:true)
      row(m("chinese_abstract"),font:zh-serif,size:10.5pt,indent:2em)
    }
  }
}
