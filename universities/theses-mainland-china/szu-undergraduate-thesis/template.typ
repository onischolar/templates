#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let margin=(x:31.75mm,y:25.4mm)
  let title-face=(..latin-serif,..zh-serif)
  let head-face=(..latin-serif,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let row(label,value)=if value!=""{block(above:13pt,below:4pt,grid(columns:(5.5em,1fr),label,value))}
  set document(title:meta.title,author:names)
  set text(font:title-face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3pt,spacing:9.75pt,justify:true)
  page(paper:"a4",margin:margin,header:none,footer:none,{
    set text(font:kai,size:16pt,weight:"bold")
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
    v(60pt)
    align(center,text([深 圳 大 学],font:head-face,size:36pt))
    v(14pt)
    align(center,text([本 科 毕 业 论 文（设计）],font:head-face,size:24pt))
    v(63pt)
    block(width:100%,inset:(x:13mm),{
      row([题目：],meta.title)
      if not blind{
        row([姓名：],names.join("、"));row([专业：],g("major"))
        row([学院（部）：],g("college"));row([学号：],g("student_id"))
        row([指导教师：],g("supervisor"));row([职称：],g("supervisor_title"))
      }
    })
    if g("deposit_date")!=""{v(20pt);align(center,g("deposit_date"))}
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"))}
    else{
      page(paper:"a4",margin:margin,header:none,footer:none,{
        set text(font:kai,size:14pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:2em,leading:9pt,spacing:9pt,justify:true)
        block(above:28pt,below:21pt,align(center,text([深圳大学本科毕业论文（设计）诚信声明],font:head-face,size:18pt,weight:"bold")))
        [本人郑重声明：所呈交的毕业论文（设计），题目《#meta.title》是本人在指导教师的指导下，独立进行研究工作所取得的成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式注明。除此之外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。本人完全意识到本声明的法律结果。]
        v(27pt)
        align(right,block(width:63%,[毕业论文（设计）作者签名：]))
        v(12pt)
        align(right,block(width:63%,[日期：　　年　月　日]))
      })
    }
    if g("ai_statement_pdf")!=""{oni-embed-pdf-pages(g("ai_statement_pdf"))}
  }
  let numbering-choice=g("heading_system")
  let number(..n)={
    let a=n.pos();let k=a.last();let h=a.len()
    let chinese=numbering("一",k)
    let forms=(
      ([#chinese、],[（#chinese）],[#k.],[（#k）]),
      ([第#chinese#[]章],[#chinese、],[（#chinese）],[#k.],[（#k）]),
      ([第#chinese#[]章],[第#chinese#[]节],[#chinese、],[（#chinese）],[#k.],[（#k）]),
      ([第#chinese#[]篇],[第#chinese#[]章],[第#chinese#[]节],[#chinese、],[（#chinese）],[#k.]),
    )
    if numbering-choice in ("1","2","3","4"){forms.at(int(numbering-choice) - 1).at(h - 1,default:str(k))}
    else{numbering("1.1",..a)}
  }
  set page(paper:"a4",margin:margin,header:none,footer:none)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:2):set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:4):set text(size:12pt)
  show outline.entry:set text(size:12pt,font:title-face)
  show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
  let parts=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  if parts.any(x=>x.func()==heading and x.at("outlined",default:true)) or slots.at("appendix",default:none) not in (none,[],[ ]){
    align(center,heading([目　录],numbering:none,outlined:false));outline(title:none,indent:1em);pagebreak(weak:true)
  }
  set page(footer:context align(center,text(size:10.5pt,counter(page).display("1"))))
  counter(page).update(1)
  block(above:0pt,below:14pt,align(center,text(meta.title,font:title-face,size:18pt,weight:"bold")))
  if g("subtitle")!=""{block(above:0pt,below:12pt,align(center,text(g("subtitle"),font:title-face,size:12pt)))}
  let summary(key,keywords,body,font: kai,sep:"；")={
    set text(font:font,size:10.5pt)
    let tag(x)=text([【#x】],size:12pt,weight:"bold")
    par([#tag(key)#body])
    if keywords.len()>0{par([#tag(if key==[摘要]{[关键词]}else{[Key words]})#keywords.join(sep)])}
  }
  if "abstract" in slots{summary([摘要],meta.keywords_list,slots.abstract)}
  set heading(numbering:number)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:title-face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let nc=counter("szu-endnote")
  let endnote(n)={
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((i:i,body:n.body)) <szu-note>#super(str(i))]
    }
  }
  let to-end(x)={
    let f=x.func()
    if f==footnote{endnote(x)}
    else if f==[].func(){x.children.map(to-end).join()}
    else if f==par{par(to-end(x.body))}
    else if f==strong{strong(to-end(x.body))}
    else if f==emph{emph(to-end(x.body))}
    else if f==link{link(x.dest,to-end(x.body))}
    else{x}
  }
  let ref-head(t)=block(above:10pt,below:7pt,sticky:true,text(t,font:kai,size:10.5pt,weight:"bold"))
  to-end(slots.body)
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    ref-head([参考文献])
    set text(font:kai,size:9pt,top-edge:1em,bottom-edge:0pt)
    render-bib(slots.bibliography,size:9pt,leading:3pt,entry-spacing:9pt,hanging-indent:0pt)
  }
  context{
    let notes=query(<szu-note>)
    if notes.len()>0{
      ref-head([注释])
      set text(font:kai,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:9pt,justify:true)
      for n in notes{par([#n.value.i. #n.value.body])}
    }
  }
  if not blind and "acknowledgements" in slots{
    block(above:10pt,below:7pt,sticky:true,text([致谢],font:(..latin-sans.slice(0,3),..zh-sans),size:12pt,weight:"bold"))
    slots.acknowledgements
  }
  if "abstract-en" in slots{summary([Abstract],meta.keywords_en_list,slots.at("abstract-en"),font:latin-serif,sep:"; ")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix, bare:{pagebreak(weak:true)
    heading([附录],numbering:none)})}
}
