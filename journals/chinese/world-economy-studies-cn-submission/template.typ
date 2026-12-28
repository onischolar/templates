#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=19pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:if h.level<=2{zh-sans}else{zh-serif},weight:"bold",size:if h.level==1{14pt}else{size},[#n#h.body])))
    })
  }
  let foot=counter(footnote)
  
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let centered(c,font:zh-serif,size:size,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,value)=if value not in ("",none,[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#value]
    })
  }
  centered(meta.title,font:zh-sans,size:22pt,weight:"bold",gap:pitch)
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:pitch,below:pitch,pad(x:18pt,{
      set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[摘要]#h(.6em)#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans,weight:"bold")[关键词]#h(.6em)#meta.keywords_list.join("；")]}
    }))
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){{
      let ap-content=s("appendix")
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
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt,weight:"bold")[参考文献])
    render-bib(s("bibliography"),size:10pt,leading:5pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:pitch)}
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if not meta.is_blind and (authors.len()>0 or g("author_bio")!="" or g("funding")!="" or g("contact")!="" or
    g("corresponding_author")!="" or has("acknowledgements")){
    pagebreak(weak:true)
    centered([作者信息（独立附件）],font:zh-sans,size:18pt,weight:"bold",gap:pitch)
    field([论文题名：],meta.title)
    for a in authors{
      field([姓名：],a.name)
      if a.affiliation_list.len()>0{field([作者单位：],a.affiliation_list.first().name)}
      if a.at("email",default:"") not in ("",none){field([电子邮箱：],a.email)}
    }
    field([通讯作者：],g("corresponding_author"))
    field([基金项目：],g("funding"))
    field([作者简介：],g("author_bio"))
    field([联系方式：],g("contact"))
    if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
  }
}
