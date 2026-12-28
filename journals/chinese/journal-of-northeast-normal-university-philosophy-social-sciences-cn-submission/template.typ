#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let present(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(b,face:zh-serif,fs:12pt,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:where==left)
    align(where,b)
  })
  let author-name(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and present(n){n}else{a.name}
    let ns=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ns.len()>0{
      super(ns.map(n=>str(units.position(u=>u==n)+1)).join(","))
    }
  }
  let org-text(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let u=raw.find(v=>v.name==n and present(v.at("name_en",default:"")))
      let name=if en{if u!=none{u.name_en}}else{n}
      if present(name){out.push(if units.len()>1{[#(i+1). #name]}else{name})}
    }
    out.join(if en{"; "}else{"；"})
  }
  row(meta.title,face:zh-kai,fs:22pt,weight:"bold",where:center,gap:18pt,sticky:true)
  if present(val("subtitle")){row([——#val("subtitle")],fs:14pt,where:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>author-name(a)).join("，"),fs:12pt,where:center)
    if units.len()>0{row([（#org-text()）],fs:10.5pt,where:center,gap:14pt)}
  }
  if present(sect("abstract")){row([#strong[［摘　要］]#sect("abstract")],fs:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[［关键词］]#meta.keywords_list.join("；")],fs:10.5pt)}
  let codes=()
  for (k,l) in (("clc","［中图分类号］"),("document_code","［文献标志码］"),("article_number","［文章编号］")){
    if present(val(k)){codes.push([#strong(l)#val(k)])}
  }
  if codes.len()>0{row(codes.join(h(2em)),fs:10.5pt)}
  if present(val("title_en")){
    row(val("title_en"),face:latin-serif,fs:14pt,weight:"bold",where:center,sticky:true)
    if authors.len()>0{
      row(authors.map(a=>author-name(a,en:true)).join(", "),face:latin-serif,fs:11pt,where:center)
      let u=org-text(en:true)
      if present(u){row([(#u)],face:latin-serif,fs:10.5pt,where:center)}
    }
  }
  if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt)}
  let details=()
  if not meta.is_blind{
    for (k,l) in (("received_date","［收稿日期］"),("funding","［基金项目］"),("author_bio","［作者简介］"),("corresponding_info","［通信作者］"),("contact_address","［联系方式］")){
      if present(val(k)){details.push([#l#val(k)])}
    }
  }
  if details.len()>0{
    context{
      let note=block(width:100%,{
        line(length:35%,stroke:.5pt)
        for d in details{row(d,fs:9pt,gap:3pt)}
      })
      if measure(note,width:159.2mm).height < 70mm{
        place(bottom,float:true,clearance:7pt,note)
      }else{note}
    }
  }
  // Editorial instructions specify circled notes renewed each page.
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:9pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let a=n.last()
      if n.len()==1{numbering("一、",a)}
      else if n.len()==2{[（#numbering("一",a)）]}
      else if n.len()==3{[#a.]}
      else if n.len()==4{[(#a)]}
      else{numbering("①",a)}
    }
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-kai,weight:"regular",size:12pt)
  show heading.where(level:2):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)
  if present(sect("body")){sect("body")}
  if present(sect("appendix")){{
      let ap-content=sect("appendix")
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
  if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
  if present(sect("bib_manual")){
    heading(numbering:none)[参考文献]
    sect("bib_manual")
  }
}
