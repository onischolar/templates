#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let grad=true
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let deg=g("degree",default:"academic_master")
  let doc=grad and deg.ends-with("doctor")
  let pro=grad and deg.starts-with("professional")
  let degree=if doc{"博士"}else{"硕士"}
  let thesis-type=if grad{degree+(if pro{"专业"}else{""})+"学位论文"}else if g("design",default:false){"本科生毕业设计"}else{"本科生毕业论文"}
  let geo=(paper:"a4",margin:30mm)
  let face=if grad{latin-serif+zh-serif}else{latin-sans.slice(0, 3) + zh-serif}
  let mid(c,n:15pt,f:zh-sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:n,top-edge:n,weight:w,c)
  })
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..geo,header:none,footer:none,numbering:none,c)
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if grad and not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    if not blind{
      if grad{grid(columns:(1fr,auto),[中图分类号：#g("cls")],[单位代码：11414],[],[学　号：#p("student_id")])}
      else{align(right,[单位代码：11414 学　号：#p("student_id")])}
      v(22mm);align(center,image("wordmark.png",width:112mm))
    }else{v(44mm)}
    v(14mm);mid(thesis-type,n:30pt,f:zh-serif)
    v(1fr)
    let rows=if grad and pro{(("论文类型",g("type")),)}else{()}
    rows += (("题目",meta.title),)
    if grad{rows += ((if pro{"专业或领域"}else{"学科专业"},g("programme")),("研究方向",g("field")),(if pro{"专业"+degree+"生"}else{degree+"生"},names.join("、")),("指导教师",p("advisor")))
      if pro{rows += (("现场导师",p("coadvisor")),)}
    }else{
      rows += (("学院名称",if blind{""}else{"继续教育学院"}),("专业名称",g("programme")),("学生姓名",names.join("、")),("指导教师",p("advisor")))
    }
    grid(columns:(33mm,1fr),column-gutter:8pt,row-gutter:10pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k+if grad{""}else{"："},font:zh-fangsong,size:16pt,weight:"bold"),
        block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),text(v,font:zh-fangsong,size:16pt,weight:"bold")))).flatten())
    v(1fr);mid(if grad{p("date")}else{[提交时间：#p("date")]},n:15pt,f:zh-fangsong)
  })}
  if doc and g("title_en")!="" {
    leaf({
      v(38pt);mid(g("title_en"),n:22pt,f:latin-serif)
      v(1fr);mid([Dissertation submitted to],n:18pt,f:latin-serif)
      mid(if blind{"****"}else{[China University of Petroleum, Beijing]},n:18pt,f:latin-serif)
      mid([in partial fulfillment of the requirements],n:18pt,f:latin-serif)
      mid([for the degree of],n:18pt,f:latin-serif)
      mid(g("degree_en",default:"Doctor of Philosophy"),n:18pt,f:latin-serif)
      if g("programme_en")!=""{mid([in],n:18pt,f:latin-serif);mid(g("programme_en"),n:18pt,f:latin-serif)}
      if not blind{v(14pt);mid([by],n:18pt,f:latin-serif);mid(g("author_en",default:names.join(", ")),n:18pt,f:latin-serif);v(14pt);mid([Dissertation Supervisor],n:18pt,f:latin-serif);mid(g("advisor_en"),n:18pt,f:latin-serif)}
      v(1fr);mid(p("date_en"),n:15pt,f:latin-serif)
    })
  }
  let mark(c,body:false)=[#metadata((c,body))<cupb-mark>]
  let head=context {
    let q=query(<cupb-mark>).filter(e=>e.location().page()<=here().page()).at(-1,default:none)
    if q==none{return}
    let (title,body)=q.value
    let institutional=(if blind{""}else{"中国石油大学（北京）"})+(if doc{"博士学位论文"}else{thesis-type})
    let h=if not grad or (body and calc.odd(counter(page).get().first())){institutional}else{title}
    mid(h,n:10.5pt)
  }
  let foot(fmt)=context mid(counter(page).display(fmt),n:10.5pt,f:if fmt=="I"{zh-serif}else{latin-sans},w:"regular")
  set page(..geo,header:head,header-ascent:10mm,footer:foot("I"),footer-descent:10mm,numbering:"I")
  counter(page).update(1)
  let chapter(..a)={
    let ns=a.pos();let l=ns.len();let n=ns.last()
    if l==1{[第#n 章#h(1em)]}
    else if l<=3{[#numbering("1.1",..(if ns.first()==0{ns.slice(1)}else{ns}))#h(1em)]}
    else if l==4{numbering("（1）",n)}
    else if l==5{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(n - 1,default:str(n))}
    else{numbering("a.",n)}
  }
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

  set heading(numbering:chapter)
  show heading:set text(font:latin-sans+zh-sans,size:12pt,top-edge:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show heading:set block(above:9pt,below:0pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:15pt,top-edge:15pt)
  show heading.where(level:1):set block(above:0pt,below:11pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  let part(t,c,body:false)={
    new();mark(t,body:body);heading(t,numbering:none);c
  }
  if grad and not blind {
    if g("statement_pdf")!=""{
      mark([声明]);place(top+left,dx:-30mm,dy:-30mm,image("/"+g("statement_pdf"),width:210mm,height:297mm,fit:"contain"));v(1pt)
    }else{
      part([声明],{
        [郑重声明：本#thesis-type 是作者个人在导师的指导下，独立进行研究工作所取得的成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他个人和集体已经发表或撰写的研究成果，也不包含为获得中国石油大学或者其它单位的学位或证书所使用过的材料。对本研究做出贡献的个人和集体，均已在论文中做了明确的说明并表示了谢意。作者和导师完全意识到本声明产生的法律后果并承担相应责任。]
        if pro{[该声明由作者和导师本人亲笔签名。]}
        v(12pt);align(right,[作者签名：　　　　　　　　日期：　　　　　 #if pro{[学校]}导师签名：　　　　　　　　日期：　　　　　 #if pro{[现场导师签名：　　　　　　　　日期：　　　　　]}])
        v(28pt);mid(thesis-type+"版权使用授权书")
        [本学位论文作者及指导教师完全了解中国石油大学（北京）学位论文版权使用的有关规定，使用方式包括但不限于：学校有权保留并向有关部门和机构送交学位论文的复印件和电子版；允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文；可以将本学位论文的全部或部分内容编入有关数据库进行检索。]
        parbreak();[本学位论文属于保密范围，保密期限　　　年，解密后适用本授权书。]
        parbreak();[本学位论文作者如需公开出版学位论文的部分或全部内容，必须征得导师书面同意，且须以中国石油大学（北京）为第一署名单位。]
        v(12pt);align(right,[作者签名：　　　　　　　　日期：　　　　　 #if pro{[学校]}导师签名：　　　　　　　　日期：　　　　　 #if pro{[现场导师签名：　　　　　　　　日期：　　　　　]}])
      })
    }
  }
  let kw(label,items,sep)=if items.len()>0{
    v(18pt)
    block({set text(font:zh-sans,weight:"bold",size:12pt);set par(first-line-indent:0pt);[#label#items.join(sep)]})
  }
  if s("abstract")!=[]{part([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if grad and s("abstract-en")!=[]{
    new();mark([ABSTRACT])
    if g("title_en")!=""{mid(g("title_en"),n:15pt,f:latin-serif);v(8pt)}
    {show heading:set text(font:latin-serif,size:15pt);heading([ABSTRACT],numbering:none)}
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")
  }
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chap(c)=c.func()==heading and c.at("depth",default:1)==1
  let body=parts(slots.body)
  if body.any(chap){
    new();mark([目　录]);mid([目　录]);v(11pt)
    show outline.entry:set text(font:face,size:12pt,top-edge:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:1em)
  }
  set page(footer:foot("1"),numbering:"1")
  counter(page).update(1)
  let intro=if grad{[引　言]}else{[前　言]}
  let fore=s("foreword")
  if fore!=[]{part(intro,fore,body:true)}
  else if s("introduction")!=[]{part(intro,s("introduction"),body:true)}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:h(1em))
  show table:set text(font:face,size:10.5pt,top-edge:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if f.numbering!=none and h!=none and h.func()==table.header and not t.children.any(c=>c.func()==table.hline){
        let cc=context if here().page()>f.location().page(){
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          block(width:100%,inset:(bottom:5pt),mid([表 #numbering(f.numbering,n)（续）],n:10.5pt,f:face,w:"regular"))
        }
        table(columns:t.columns,align:t.align,stroke:none,
          table.header(table.cell(colspan:t.columns.len(),inset:0pt,cc),table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let nums(c,k,app:false)={
    set figure(numbering:n=>numbering(if app{"A.1"}else{"1.1"},calc.max(k,1),n))
    set math.equation(numbering:n=>[(#numbering(if app{"A-1"}else{"1.1"},calc.max(k,1),n))],supplement:[式])
    c
  }
  let i=0
  let seen=false
  for c in body{
    if chap(c) {
      if seen or fore!=[] or s("introduction")!=[]{new()}
      seen=true
      if c.body in ([绪论],[引言],[前言]) and i==0 and fore==[] and s("introduction")==[]{
        mark(intro,body:true);original-heading(c,intro)
      }else{
        i+=1;mark([第#(i)章　#c.body],body:true);reset();c
      }
    }else{nums(c,i)}
  }
  if s("conclusion")!=[]{part([结　论],s("conclusion"),body:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    part([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt),body:true)
  }
  if s("appendix")!=[]{
    let a=parts(slots.appendix)
    if not a.any(chap){part([附录A],nums(slots.appendix,1,app:true),body:true)}
    else{
      let i=0
      for c in a{
        if chap(c){i+=1;reset();new();mark([附录#numbering("A",i)　#c.body],body:true);original-heading(c,[附录#numbering("A",i)　#c.body])}
        else{nums(c,i,app:true)}
      }
    }
  }
  if not blind and s("acknowledgements")!=[]{part([致　谢],slots.acknowledgements,body:true)}
  if not blind and grad and s("publications")!=[]{part([攻读学位期间取得的研究成果],slots.publications,body:true)}
  if not blind and grad and g("back_pdf")!=""{oni-embed-pdf-pages(g("back_pdf"),pages:(1,))}
}
