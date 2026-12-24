#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let phd=false
  let g(k)=meta.at(k,default:"")
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let a=if b{()}else{meta.authors.map(x=>x.name)}
  let degree=if phd{"博士"}else{"硕士"}
  let school="华中师范大学"
  let face=latin-serif+zh-serif
  let bold=latin-serif.slice(0,-2)+zh-sans
  let size=if phd{10.5pt}else{12pt}
  let leading=if phd{19pt-size}else{.25*size}
  let sheet=(paper:"a4",margin:(top:39mm,bottom:35mm,left:if phd{29mm}else{28mm},right:if phd{29mm}else{30mm}))
  let cover=(paper:"a4",margin:(x:34mm,y:24mm))
  let new()=pagebreak(weak:true)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let txt(value,n,f:face,w:"regular")=text([#value],size:n,font:f,weight:w)
  let c(value,n:16pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    txt(value,n,f:f,w:w)
  })
  let leaf(x)=page(..cover,numbering:none,header:none,footer:none,x)
  let rows(r,n:18pt,cover:false)={
    let r=if b{r.filter(((k,v))=>v!="")}else{r}
    if r.len()>0{
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      grid(columns:((if cover{9.25}else{5})*n,1fr),row-gutter:if cover{10pt}else{13pt},column-gutter:0pt,
        ..r.map(((k,v))=>(txt([#k：],n,f:bold,w:"bold"),txt(v,if cover{22pt}else{n},f:if cover{zh-fangsong}else{face},w:if cover{"bold"}else{"regular"}))).flatten())
    }
  }
  let asset(k)=if p(k)!=""{
    let x=g(k+"_count")
    let n=if x.match(regex("^[1-9][0-9]?$"))==none{1}else{int(x)}
    oni-embed-pdf-pages(p(k),pages:range(1,n+1))
  }
  let sub=if g("subtitle")==""{[]}else{[——#g("subtitle")]}
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:size,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:0pt,justify:true)
  if not b and g("spine")==true{
    page(width:24mm,height:297mm,margin:(x:2mm,y:24mm),header:none,footer:none,numbering:none,{
      let st=(g("year")+meta.title+a.join("、")).clusters()
      let k=calc.min(14,580/calc.max(1,st.len()))*1pt
      align(center,stack(dir:ttb,spacing:1pt,..st.map(x=>txt(x,k,f:zh-fangsong))))
    })
  }
  leaf({
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:15pt,
      txt([分类号],12pt,f:bold,w:"bold"),align(right,txt([密级 #p("access")],12pt,f:bold,w:"bold")),
      txt([U D C],13.3pt,w:"bold"),align(right,txt([编号],12pt,f:bold,w:"bold")))
    v(.6fr)
    if not b{align(center,image("wordmark.png",width:86.5mm));v(.25fr)}
    c((degree+"学位论文").clusters().join(" "),n:32pt,f:bold,w:"bold")
    v(.95fr)
    c(meta.title,n:30pt,f:zh-kai,w:"bold")
    if sub!=[]{v(7pt);c(sub,n:22pt,f:zh-kai,w:"bold")}
    v(.8fr)
    rows((("学位申请人姓名",a.join("、")),("申请学位学生类别",if p("candidate_type")==""{if phd{"博士"}else{"全日制硕士"}}else{p("candidate_type")}),
      ("申请学位学科专业",g("major")),("指导教师姓名",p("advisor"))),n:16pt,cover:true)
    v(.3fr)
  })
  leaf({
    v(21mm);c(degree+"学位论文",n:26pt,f:bold,w:"bold")
    v(.65fr);c(meta.title,n:22pt,f:bold,w:"bold")
    if sub!=[]{v(7pt);c(sub,n:18pt,f:bold,w:"bold")}
    v(.8fr)
    block(inset:(left:20mm),rows((("论文作者",a.join("、")),("指导教师",p("advisor")),("学科专业",g("major")),("研究方向",g("research")))))
    v(1fr)
    if not b{c([#school#p("college")],n:18pt,f:bold,w:"bold");v(10pt)}
    c(g("date"),n:18pt,f:bold,w:"bold");v(11mm)
  })
  leaf({
    set text(lang:"en",font:latin-serif)
    let title=g("title_en")
    let name=if p("author_en")==""{a.join("、")}else{p("author_en")}
    let subject=g("major_en")
    let field=g("research_en")
    let adviser=p("advisor_en")
    let college=p("college_en")
    if phd{v(16mm);c([Dissertation],n:36pt,f:latin-serif,w:"bold");v(.75fr)}
    else{v(18mm)}
    if title!=""{c(title,n:30pt,f:latin-serif,w:"bold");v(.8fr)}
    if not phd{
      c(emph([A Thesis]),n:16pt,f:latin-serif);v(8pt)
      c([Submitted in Partial Fulfillment of the Requirement],n:16pt,f:latin-serif);v(8pt)
      if not b or g("degree_en")!="" or subject!=""{
        c(emph([For the #if g("degree_en")==""{box(line(length:25mm,stroke:.4pt))}else{g("degree_en")} Degree#if subject!=""{[ in #subject]}else if not b{[ in #box(line(length:25mm,stroke:.4pt))]}]),n:16pt,f:latin-serif)
      }
      v(.5fr)
    }
    if not b or name!=""{c([By],n:16pt,f:latin-serif,w:"bold");v(8pt);c(name,n:16pt,f:latin-serif,w:"bold");v(8pt)}
    if phd{
      for (tag,value) in (("Supervisor",adviser),("Specialty",subject),("Research Area",field)){
        if not b or value!=""{c([#tag: #value],n:16pt,f:latin-serif,w:"bold");v(8pt)}
      }
    }else{c([Postgraduate Program],n:16pt,f:latin-serif,w:"bold");v(8pt)}
    v(.7fr)
    if college!=""{c(college,n:16pt,f:latin-serif,w:"bold");v(8pt)}
    if not b{c([Central China Normal University],n:16pt,f:latin-serif,w:"bold")}
    if not phd and not b{
      v(.45fr);set text(size:14pt);set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
      [Supervisor: #adviser];v(8pt)
      [Academic Title: #p("advisor_title_en") #h(1fr) Signature #line(length:30mm,stroke:.5pt)];v(8pt)
      align(right,[Approved]);v(8pt)
    }else{v(12pt)}
    if phd{c(g("date_en"),n:16pt,f:latin-serif,w:"bold")}else{align(right,txt(g("date_en"),14pt,f:latin-serif))}
    v(8mm)
  })
  if not b{
    if p("declaration_pdf")!=""{asset("declaration_pdf")}
    else{leaf({
      set text(font:bold,size:12pt)
      set par(leading:10pt)
      c([华中师范大学学位论文原创性声明和使用授权说明],n:18pt,f:bold,w:"bold")
      v(22pt);c([原创性声明],n:16pt,f:bold);v(16pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师指导下，独立进行研究工作所取得的研究成果。除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]
      v(15pt);[作者签名：　　　　　　　日期：　　年　　月　　日]
      v(21pt);c([学位论文版权使用授权书],n:16pt,f:bold);v(16pt)
      [学位论文作者完全了解华中师范大学有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属华中师范大学。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。（保密的学位论文在解密后遵守此规定）]
      v(11pt);[保密论文注释：本学位论文属于保密，在　　　年解密后适用本授权书。];v(7pt)
      [非保密论文注释：本学位论文不属于保密范围，适用本授权书。]
      v(12pt);[作者签名：　　　　　　　导师签名：];v(7pt)
      [日期：　　年　月　日　　　日期：　　年　月　日]
      v(12pt)
      [本人已经认真阅读“CALIS 高校学位论文全文数据库发布章程”,同意将本人的学位论文提交“CALIS 高校学位论文全文数据库”中全文发布,并可按“章程”中的规定享受相关权益。同意论文提交后滞后：□半年；□一年；□二年发布。]
      v(12pt);[作者签名：　　　　　　　导师签名：];v(7pt)
      [日期：　　年　月　日　　　日期：　　年　月　日]
    })}
    asset("ai_pdf")
  }
  let chapter(..xs)={
    let ns=xs.pos()
    if g("humanities")==true and ns.len()==1{[第#numbering("一",ns.first())章]}
    else{numbering("1.1",..ns)}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let d=it.level
    let abs=it.body==[Abstract]
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if d==1{center}else{left},block(inset:(left:if d==1{0pt}else{2*size}),above:12pt,below:8pt,sticky:true,
      txt(it,(16pt,14pt,12pt).at(d - 1,default:12pt),f:if abs{latin-serif}else{bold},w:"bold")))
  }
  let sec(title,x,listed:true)={new();heading(title,numbering:none,outlined:listed);x}
  let kw(title,values,sep)=if values.len()>0{
    v(11pt);block({set par(first-line-indent:0pt);[#strong(title)#values.join(sep)]})
  }
  let folio(kind)=context{
    align(if not phd{center}else if calc.rem(here().page(),2)==1{right}else{left},
      txt(counter(page).display(kind),10.5pt,f:latin-serif))
  }
  let at-page(loc)={
    let m=query(<cc-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  show outline.entry:it=>{
    let elem=it.element
    let lhs=txt(it.body(),size,w:if elem.level==1{"bold"}else{"regular"})
    link(elem.location(),it.indented(it.prefix(),[
      #lhs#h(.2em)#box(width:1fr,it.fill)#h(.2em)#context numbering(at-page(elem.location()),..counter(page).at(elem.location()))
    ]))
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:8mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  counter(page).update(1)
  if s("abstract")!=[]{sec([摘　　要],{s("abstract");kw([关键词：],meta.keywords_list,"；")})}
  if s("abstract-en")!=[]{
    sec([Abstract],{set text(lang:"en",font:latin-serif);s("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})
  }
  new();set page(..sheet,header:none,footer:none,numbering:none)
  let body=nodes(slots.body)
  if body.any(root){sec([目　　录],outline(title:none,depth:3,indent:1em),listed:false)}
  new();set page(..sheet,header:none,footer:folio("1"),footer-descent:8mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<cc-main>]
  show super:it=>{
    let parts=nodes(it.body)
    let strings=parts.map(x=>x.at("text",default:""))
    if (parts.len()==5 and strings.first()=="[" and strings.last()=="]" and strings.at(2)==":" and
      strings.at(1).match(regex("^[0-9]+$"))!=none and strings.at(3).match(regex("^[0-9]+([–-][0-9]+)?$"))!=none){
      super(parts.first()+parts.at(1)+parts.last()+parts.at(3))
    }else{it}
  }
  let circ(n)=if n>=1 and n<=20{str.from-unicode(0x245f+n)}else{[（#n）]}
  set footnote(numbering:n=>context{
    let loc=here()
    let first=query(footnote).find(x=>x.location().page()==loc.page())
    let baseline=if first==none{n}else{counter(footnote).at(first.location()).first()}
    circ(calc.max(1,n - baseline + 1))
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:size)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:"1",number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(parts,app:false)={
    let k=0
    for x in parts{
      if root(x){
        new();reset();k+=1
        if app{
          let h=heading([附录#k　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(1,k)
        let fmt(n)=[#j#(".")#n]
        set figure(numbering:fmt)
        set math.equation(numbering:n=>[（#fmt(n)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:size,leading:leading,entry-spacing:0pt))
  }
  if s("appendix")!=[]{
    let original=nodes(s("appendix"))
    let first=original.position(root)
    let parts=if first==none{original}else{
      let prefix=original.slice(0,first);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
    }
    if parts.any(root){series(parts,app:true)}else{sec([附　　录],s("appendix"))}
  }
  if s("extended-abstract")!=[]{sec([详细中文摘要],s("extended-abstract"))}
  if phd and not b and s("publications")!=[]{sec([攻读学位期间发表的学术论文],s("publications"))}
  if not b and s("acknowledgements")!=[]{sec([致谢],s("acknowledgements"))}
}
