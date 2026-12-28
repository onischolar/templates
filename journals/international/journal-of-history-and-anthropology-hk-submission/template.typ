#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",region:"TW",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt)
  let row(c,face:zh-serif,size:11pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:5.5pt,spacing:5.5pt,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,size:18pt,weight:"bold",pos:center,above:10pt,below:12pt,sticky:true)
  if has(m("subtitle")){row([——#m("subtitle")],size:14pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),size:12pt,pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{row(units.join("　"),size:11pt,pos:center,sticky:true)}
    let notes=()
    if has(m("author_bio")){notes.push(m("author_bio"))}
    if has(m("contact")){notes.push(m("contact"))}
    let details=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if details.len()>0{notes.push(details.join("；"))}
    if has(m("funding")){notes.push(m("funding"))}
    if has(s("acknowledgements")){notes.push(s("acknowledgements"))}
    if notes.len()>0{
      footnote(notes.join(parbreak()),numbering:_=>[])
      counter(footnote).update(0)
    }
  }
  if has(s("abstract")){
    row([提要],weight:"bold",pos:center,above:12pt,sticky:true)
    row(s("abstract"),indent:2em)
  }
  if meta.keywords_list.len()>0{
    row([#strong[關鍵詞：]#meta.keywords_list.join("、")],below:10pt)
  }
  if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if names.len()>0{row(names.join(", "),face:latin-serif,pos:center,sticky:true)}
    if units.len()>0{row(units.join("; "),face:latin-serif,pos:center,sticky:true)}
  }
  if has(s("abstract-en")){
    row([Abstract],face:latin-serif,weight:"bold",pos:center,sticky:true)
    row(s("abstract-en"),face:latin-serif,indent:2em)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif,below:12pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a)")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading:set text(font:zh-serif,size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  show quote.where(block:true):q=>block(width:100%,{
    set par(first-line-indent:0pt)
    pad(x:2em,q.body)
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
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
          if ns.len() == 1 { "附錄 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附錄])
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
          heading(numbering:none)[附錄 A]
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
  if has(s("bib_manual")){footnote(s("bib_manual"))}
}
