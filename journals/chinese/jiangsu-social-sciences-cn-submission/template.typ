#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("[1]"))
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let names=authors.map(a=>a.name).join("　")
  let funding=authors.len()>0 and has(get("funding"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:80pt,top:76pt,bottom:78pt),numbering:"· 1 ·")
  set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.1pt,spacing:7.1pt)
  let row(c,fs:9pt,face:zh-kai,where:left,gap:4pt,weight:"regular",pitch:16.1pt,sticky:false)=block(width:100%,above:gap,below:gap,sticky:sticky,{
    set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,justify:where==left,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs))
    align(where,c)
  })
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8.5pt,top-edge:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:true)
  row([#meta.title#if funding{footnote(numbering:"*",get("funding"))}],fs:25pt,face:zh-serif,weight:"bold",where:center,gap:12pt,pitch:31pt)
  counter(footnote).update(0)
  if authors.len()>0{row(names,fs:14pt,face:zh-strong,where:center,gap:9pt,pitch:20pt)}
  if has(slot("abstract")){row([#text(font:zh-strong)[内容提要]　#slot("abstract")],gap:7pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]　#meta.keywords_list.join("　")])}
  if authors.len()>0{
    for a in authors{
      let aff=a.affiliation_list.map(u=>u.name).filter(has)
      if aff.len()>0{row([#a.name，#aff.join("；")])}
    }
    if has(get("author_bio")){row(get("author_bio"),gap:6pt)}
  }
  let h-number(..nums)={
    let a=nums.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[#n.]}
    else if a.len()==3{[(#n)]}
    else{[#numbering("①",n)]}
  }
  set heading(numbering:h-number)
  show heading:set text(font:zh-kai,size:10pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6.1pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>align(center,h)
  show heading.where(level:2):h=>block(inset:(left:2em),h)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:7.1pt,below:7.1pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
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
  if authors.len()>0 and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  // Automatic citations are already fully printed in their page footnotes.
  // Preserve the author's explicitly supplied textual references only once.
  if has(slot("bib_manual")){row(slot("bib_manual"),fs:8.5pt,face:zh-serif)}
  if authors.len()>0{
    if has(get("contact")){row([联系方式：#get("contact")])}
    for a in authors{if has(a.at("email",default:"")){row([#a.name：#a.email])}}
  }
  if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,weight:"bold",where:center,gap:8pt,pitch:17pt,sticky:has(slot("abstract-en")))}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:10pt,pitch:16pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:10pt,pitch:16pt)}
}
