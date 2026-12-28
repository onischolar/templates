#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=12pt
  let pitch=22pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let title(c,font:zh-serif,size:18pt)=if has(c){
    block(width:100%,above:10pt,below:10pt,sticky:true,align(center,{
      set text(font:font,size:size,weight:"bold",top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
      c
    }))
  }
  let field(label,c,indent:0pt)=if has(c){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:true)
      [#strong(label)#c]
    })
  }
  if not meta.is_blind and (authors.len()>0 or has(p("funding")) or has(p("corresponding_author")) or has(s("acknowledgements"))){
    title(meta.title)
    for a in authors{
      field([作者：],a.name)
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{field([单位：],units.join("；"))}
      if has(a.at("email",default:"")){field([电子邮件：],a.email)}
    }
    field([通信作者：],p("corresponding_author"))
    field([通信地址：],p("address"))
    field([联系电话：],p("phone"))
    field([电子邮件：],p("email"))
    field([作者简介：],p("bio"))
    field([资助项目：],p("funding"))
    field([致谢：],s("acknowledgements"))
    pagebreak(weak:true)
  }
  title(meta.title)
  field([摘要：],s("abstract"))
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  field([JEL分类号：],p("jel"))
  let section(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[(#n) ]}
  }
  set heading(numbering:section)
  let separate=heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3))
  show separate:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show separate:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,align(center,text(font:zh-strong,size:14pt,weight:"bold",[#n#h.body])))
  }
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:12pt,weight:"bold")
  let inline(it)=context{
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    [#strong[#n#it.body]#h(.5em)]
  }
  show heading.where(level:4):inline
  show heading.where(level:5):inline
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure:set block(width:100%,above:10pt,below:10pt)
  show figure.caption:set text(font:zh-strong,size:11pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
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
        oni-run-in-headings(run.join(),levels:(4,5))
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
  if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,sticky:true,above:lead,below:lead,strong[参考文献：])
    let manual=s("bib_manual")
    let entries=slots.at("bib_entries",default:())
    if has(manual) and entries.len()==0{manual}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:6pt,hanging-indent:2em)}
  }
  if has(p("title_en")){title(p("title_en"),font:latin-serif,size:14pt)}
  field([Abstract: ],s("abstract-en"))
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
}
