#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(body,size:10.5pt,face:zh-serif,pos:left,weight:"regular",above:4pt,below:4pt,sticky:false,side:0pt,indent:0pt)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,inset:(left:side,right:side),{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,body)
    })
  }
  let tagged(key,value)=if has(value){
    row([#text(font:zh-strong,weight:"bold")[［#key］]#value],size:9pt)
  }
  if signed and (authors.len()>0 or has(m("author_bio")) or has(m("title_note")) or has(m("funding")) or has(m("contact")) or has(s("acknowledgements"))){
    row(meta.title,size:22pt,pos:center,weight:"bold",below:8pt,sticky:true)
    if has(m("subtitle")){row([——#m("subtitle")],size:16pt,pos:center,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>a.name).join("　"),size:14pt,pos:center)
      for a in authors{
        let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
        if units.len()>0{row([#a.name：#units.join("；")],size:9pt)}
        if has(a.at("email",default:"")){row([#a.name：#a.email],size:9pt)}
      }
    }
    let english=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if english.len()>0{row(english.join(", "),size:11pt,face:latin-serif,pos:center)}
    let front-notes=()
    for (key,value) in (("题注",m("title_note")),("基金项目",m("funding")),("作者简介",m("author_bio"))){
      if has(value){front-notes.push([#text(font:zh-strong,weight:"bold")[［#key］]#value])}
    }
    if front-notes.len()>0{
      row(footnote(front-notes.join(parbreak()),numbering:_=>[]),size:9pt)
    }
    tagged("联系方式",m("contact"))
    tagged("致谢",s("acknowledgements"))
    pagebreak(weak:true)
    counter(footnote).update(0)
  }
  row(meta.title,size:22pt,pos:center,weight:"bold",below:8pt,sticky:true)
  if has(m("subtitle")){row([——#m("subtitle")],size:16pt,pos:center,sticky:true)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[［关键词］]#meta.keywords_list.join("；")],size:9pt,side:14pt,indent:14pt)}
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[［摘　要］]#s("abstract")],size:9pt,side:14pt,indent:14pt)
  }
  let codes=()
  if has(m("clc")){codes.push([［中图分类号］#m("clc")])}
  if has(m("document_code")){codes.push([［文献标识码］#m("document_code")])}
  if codes.len()>0{row(codes.join("　"),size:9pt,side:14pt,indent:14pt)}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(m("title_en"),face:latin-serif,size:11pt,weight:"bold",pos:center,sticky:true,side:14pt)
    if meta.keywords_en_list.len()>0{
      row([#text(weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,face:latin-serif,side:14pt)
    }
    if has(s("abstract-en")){
      row([#text(weight:"bold")[Abstract: ]#s("abstract-en")],face:latin-serif,size:10pt,side:14pt)
    }
  }
  if has(s("body")) and (has(s("abstract")) or has(s("abstract-en"))){pagebreak(weak:true)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("(1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:11pt)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:2):set pad(left:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
    {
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
    }
  }
  if has(s("bibliography")) or has(s("notes")){
    row([［注释］],face:zh-strong,size:9pt,pos:center,sticky:true)
    if has(s("notes")){s("notes")}
    set text(size:9pt,top-edge:9pt)
    if has(s("bibliography")){render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)}
  }
}
