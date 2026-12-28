#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k, default:"")=meta.at(k,default:default)
  let blind=meta.is_blind
  let hd=[Beijing Institute of Technology Bachelor’s Thesis]
  let edge=(top:35mm,bottom:26mm,left:30mm,right:26mm)
  let w=(210 - 30 - 26)*1mm
  let mid(c,n,font:latin-serif,weight:"regular")=align(center,text(c,font:font,size:n,weight:weight))
  let head=stack(dir:ttb,spacing:0pt,
    align(center,move(dy:-5.3pt,text(hd,size:14pt,font:latin-serif))),
    line(length:100%,stroke:.6pt),
  )
  let foot(n)=context align(center,text(font:latin-serif,size:10.5pt,counter(page).display(n)))
  let side(c,with-head:false)=page(paper:"a4",margin:edge,header:if with-head {head}else{none},header-ascent:3.85mm,footer:none,c)
  let author=if blind {""}else{meta.authors.map(a=>a.name).join(", ")}
  set document(title:meta.title,author:if blind {()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:10pt,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true),justify:true)
  show heading: set text(font:latin-serif,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading: set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(below:13pt)
  show heading.where(level:4): set block(below:12pt)
  if not blind {
    side({
      set text(font:latin-serif,size:14pt,top-edge:.83em,bottom-edge:.17em)
      set par(first-line-indent:0pt,justify:false,leading:6pt)
      v(58pt);align(center,image("assets/wordmark.png",width:98.7mm,alt:"Beijing Institute of Technology"))
      v(23pt);mid([Beijing Institute of Technology],26pt,weight:"bold")
      v(14pt);mid([Bachelor’s Thesis],26pt,weight:"bold")
      v(1fr);mid(meta.title,22pt,weight:"bold")
      v(1fr)
      let entries=(("School",g("school")),("Degree",g("degree")),("Author",author),
        ("Student ID",g("student_id")),("Supervisor",g("supervisor")),("Co-Supervisor",g("co_supervisor"))).filter(pair=>pair.last()!="")
      align(center,block(width:126mm,grid(columns:(30mm,1fr),row-gutter:10pt,column-gutter:2mm,
        ..entries.map(((k,v))=>(align(right,box([#k:])),align(center,[#v]))).flatten())))
      v(1.5fr)
      if g("submitted")!="" {mid(g("submitted"),16pt)}
      v(5pt)
    })
    if g("signed_statement")!="" {
      oni-embed-pdf-pages(g("signed_statement"),pages:range(1,calc.max(1,calc.floor(g("statement_pages",default:1)))+1))
    } else {
      side(with-head:true,{
        set par(first-line-indent:(amount:2em,all:true),leading:3.8pt,spacing:3.8pt)
        v(24pt);mid([原创性声明 Statement of Originality],18pt,font:zh-sans,weight:"bold")
        v(11pt)
        [本人郑重声明：所呈交的毕业设计（论文），是本人在指导老师的指导下独立进行研究所取得的成果。除文中已经注明引用的内容外，本文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。特此申明。]
        parbreak()
        text(font:latin-sans)[I, #box(width:18mm,line(length:18mm,stroke:.5pt)), solemnly declare: the submitted graduation design (thesis), is the research achievement completed independently by myself under the guidance of the supervisor. This article does not contain any research published or written by any other individual or group, except as already referenced in this paper. Individuals and groups that have made important contributions to the study of this paper are clearly indicated and cited in the paper.]
        v(10pt);[Student (Signature):　　　　　　　 Date:]
        v(18pt);mid([关于使用授权的声明 State of Use Authorization],18pt,font:zh-sans,weight:"bold")
        v(11pt)
        [本人完全了解北京理工大学有关保管、使用毕业设计（论文）的规定，其中包括：①学校有权保管、并向有关部门送交本毕业设计（论文）的原件与复印件；②学校可以采用影印、缩印或其它复制手段复制并保存本毕业设计（论文）；③学校可允许本毕业设计（论文）被查阅或借阅；④学校可以学术交流为目的，复制赠送和交换本毕业设计（论文）；⑤学校可以公布本毕业设计（论文）的全部或部分内容。]
        parbreak()
        [I fully understand the regulations on the storage, use of graduation design (thesis) in Beijing Institute of Technology. Beijing Institute of Technology has the right to (1) keep, and to the relevant departments to send the original or copy of this graduation design (thesis); (2) copy and preserve this graduation design (thesis) by photocopying, miniature or other means of reproduction; (3) allow this graduation design (thesis) to be read or borrowed; (4) for the purpose of academic exchange, copy, give and exchange this graduation design (thesis); (5) publish all or part of the contents of this graduation design (thesis).]
        v(6pt);[Student (Signature):　　　　　　　 Date:];parbreak();[Supervisor (Signature):　　　　　　Date:]
      })
    }
  }
  set page(paper:"a4",margin:edge,numbering:"I",header:head,header-ascent:3.85mm,footer:foot("I"),footer-descent:2.93mm)
  counter(page).update(1)
  let section(c,b,listed:true)={pagebreak(weak:true);heading(c,numbering:none,outlined:listed);b}
  let kw(label,words,sep)=if words.len()>0 {
    v(10pt);block({set par(first-line-indent:0pt);strong(label);h(.4em);words.join(sep)})
  }
  if "abstract" in slots {
    pagebreak(weak:true)
    if g("title_zh")!="" {mid(g("title_zh"),18pt,font:zh-sans,weight:"bold");v(14pt)}
    show heading:set text(font:zh-sans)
    heading([摘　要],numbering:none)
    slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots {
    pagebreak(weak:true)
    mid(meta.title,16pt,weight:"bold");v(14pt)
    heading([Abstract],numbering:none)
    slots.at("abstract-en");kw([Key Words:],meta.keywords_en_list,"; ")
  }
  pagebreak(weak:true)
  heading([Table of Contents],numbering:none,outlined:g("contents_self_entry")==true)
  {
    show outline.entry: set par(first-line-indent:0pt,leading:8pt)
    outline(title:none,depth:3,indent:12pt)
  }
  pagebreak(weak:true,to:if not blind and g("recto_start")==true {"odd"}else{none})
  set page(numbering:"1",footer:foot("1"))
  counter(page).update(1);counter(heading).update(0)
  show figure: set block(above:12pt,below:12pt)
  show figure.caption: set text(font:zh-serif,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt)
  show figure.caption: set align(center)
  show figure.where(kind:table): set figure.caption(position:top)
  show table: set text(font:zh-serif,size:10.5pt)
  show table: set par(first-line-indent:0pt)
  let original-heading(x,body,level:none,numbering:none)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-depth=fields.remove("depth",default:none)
    let old-body=fields.remove("body")
    fields.insert("level",if level==none{x.depth}else{level})
    fields.insert("numbering",numbering)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  let render(body,appendix:false)={
    let xs=if body.func()==[].func(){body.children}else{(body,)}
    let h(x)=x.func()==heading and x.depth==1 and x.at("outlined",default:true)
    let part(group,i)={
      let fmt(n)=numbering(if appendix {"A-1"}else{"1-1"},i,n)
      show figure.where(kind:image):set figure(numbering:fmt,supplement:[Figure])
      show figure.where(kind:table):set figure(numbering:fmt,supplement:[Table])
      set math.equation(numbering:n=>[(#fmt(n))],supplement:[Eq.])
      set heading(numbering:(..n)=>numbering(if appendix {"A.1"}else{"1.1"},i,..n.pos().slice(1)))
      group.join()
    }
    let chunk=();let n=0
    for x in xs {
      if h(x) {
        part(chunk,calc.max(1,n));chunk=();n+=1
        if not appendix {pagebreak(weak:true)}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if appendix {original-heading(x,[Appendix #numbering("A",n) #x.body],level:2)}
        else {original-heading(x,[Chapter #n #x.body])}
        counter(heading).update((n,0))
      }else{chunk.push(x)}
    }
    part(chunk,calc.max(1,n))
  }
  render(slots.body)
  if "conclusions" in slots {section([Conclusions],slots.conclusions)}
  if slots.bibliography!=none and slots.bibliography!=[] { section([References],render-bib(slots.bibliography,size:10.5pt,leading:11.5pt)) }
  if "appendix" in slots {
    section([Appendices],[])
    render(slots.appendix,appendix:true)
  }
  if not blind and "acknowledgements" in slots {section([Acknowledgements],slots.acknowledgements)}
}
