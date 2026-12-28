#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26.5mm,top:25mm,bottom:24mm),footer:context{
    set text(font:latin-serif,size:9pt)
    set par(first-line-indent:0pt)
    align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))
  })
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt,baseline:16pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(2pt,baseline - size),spacing:calc.max(2pt,baseline - size),justify:pos==left)
      align(pos,c)
    })
  }
  let frontnotes=()
  if not meta.is_blind{
    if has(m("funding")){frontnotes.push(m("funding"))}
    if has(s("acknowledgements")){frontnotes.push(s("acknowledgements"))}
  }
  row([#meta.title#if frontnotes.len()>0{footnote(frontnotes.join(parbreak()))}],size:22pt,weight:"bold",pos:center,above:10pt,below:13pt,sticky:true,baseline:28pt)
  if has(m("subtitle")){row([——#m("subtitle")],size:18pt,pos:center,sticky:true,baseline:24pt)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),face:zh-kai,size:11pt,pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{row(units.join("；"),face:zh-kai,size:11pt,pos:center,sticky:true)}
  }
  if has(s("abstract")){row([#text(font:zh-serif)[[摘 要]] #s("abstract")],face:zh-kai,size:11pt,above:10pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-serif)[[關鍵詞]] #meta.keywords_list.join("　")],face:zh-kai,size:11pt)}
  if authors.len()>0{
    if has(m("author_bio")){row([#text(font:zh-serif)[[作者簡介]] #m("author_bio")],face:zh-kai,size:11pt)}
    if has(m("contact")){row(m("contact"),size:10pt)}
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{row(emails.join("；"),size:10pt)}
  }
  if has(m("title_en")){row(m("title_en"),face:latin-serif,size:15pt,weight:"bold",pos:center,above:12pt,below:10pt,sticky:true,baseline:19pt)}
  if authors.len()>0{
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0{row(names.join(", "),face:latin-serif,size:10pt,pos:center,sticky:true,baseline:13pt)}
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if units.len()>0{row(units.join("; "),face:latin-serif,size:10pt,pos:center,sticky:true,baseline:13pt)}
  }
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:9.5pt,baseline:13pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join(", ")],face:latin-serif,size:9.5pt,baseline:13pt)}
  if authors.len()>0 and has(m("author_bio_en")){row([#strong[Author:] #m("author_bio_en")],face:latin-serif,size:9.5pt,baseline:13pt)}
  if has(s("body")) and (has(s("abstract")) or has(s("abstract-en")) or authors.len()>0){pagebreak(weak:true)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","①")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading.where(level:1):set text(font:zh-kai,size:14pt,weight:"regular")
  show heading.where(level:1):it=>block(width:100%,above:18pt,below:18pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    align(center,it)
  })
  show heading.where(level:2):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:2):it=>block(width:100%,above:6pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    pad(left:2em,it)
  })
  show heading.where(level:3):it=>[#if it.numbering!=none{context counter(heading).display(it.numbering)}#it.body#h(.5em)]
  show heading.where(level:4):it=>[#if it.numbering!=none{context counter(heading).display(it.numbering)}#it.body#h(.5em)]
  show heading.where(level:5):it=>[#if it.numbering!=none{context counter(heading).display(it.numbering)}#it.body#h(.5em)]
  show quote.where(block:true):q=>block(width:100%,{
    set text(font:zh-kai)
    set par(first-line-indent:(amount:2em,all:true))
    pad(left:2em,q.body)
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  oni-run-in-headings(s("body"),levels:(3,4,5))
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附錄 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附錄])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        oni-run-in-headings(run.join(),levels:(3,4,5))
      }
      if not ap-has-title {
        heading(numbering:none)[附錄 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if has(s("notes")){s("notes")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
}
