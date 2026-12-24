#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm))
  let g(k)=meta.at(k,default:"")
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let authors=if b{()}else{meta.authors.map(a=>a.name)}
  let name=authors.join("、")
  let foreign=g("foreign_language")==true
  let face=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let br()=pagebreak(weak:true)
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let cen(c,n:16pt,font:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text([#c],font:font,size:n,weight:w)
  })
  let chap(..l)={
    let vals=l.pos();let n=vals.last()
    if vals.len()==4{[#n、]}
    else if vals.len()==5{[（#n）]}
    else if foreign{[#numbering(("I","A","a").at(vals.len() - 1,default:"1"),n)#h(.5em)]}
    else{[#numbering("1.1",..vals)#h(.5em)]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  leaf({
    v(28mm);cen([本科毕业设计（论文）],n:30pt)
    v(1fr);cen(meta.title,n:22pt)
    if foreign and g("title_en")!=""{v(10pt);cen(g("title_en"),n:18pt,font:latin-serif)}
    v(1fr)
    let fields=(([学　　院：],p("department")),([专　　业：],p("major")),([年级班别：],p("class_group")),
      ([学　　号：],p("student_id")),([学生姓名：],name),([指导教师：],p("advisor")))
    align(center,block(width:90%,grid(columns:(92pt,1fr),align:left+horizon,row-gutter:11pt,
      ..fields.map(((k,v))=>(text(k,font:hei,size:16pt,weight:"bold"),cen(v,n:16pt))).flatten())))
    v(1fr);cen(g("date"));v(14mm)
  })
  if not b and g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"),pages:(1,))}
  let standalone(title,font:hei,listed:true)={
    show heading:it=>block(width:100%,sticky:true,cen(it.body,font:font))
    heading(title,numbering:none,outlined:listed)
  }
  let words(t,x,sep,font:hei)=if x.len()>0{
    v(12pt)
    block(inset:(left:2em),{set par(first-line-indent:0pt);text(t,font:font,size:14pt,weight:"bold");x.join(sep)})
  }
  let seq=nodes(slots.body)
  set heading(numbering:chap)
  set page(..sheet,header:none,footer:none,numbering:none)
  if "abstract" in slots{
    standalone(if g("design")==true{[设计总说明]}else{[摘要]},listed:false)
    v(12pt);slots.abstract;words([关键词：],meta.keywords_list,"，")
    if p("project_source")!=""{v(14pt);block(text([注：本设计（论文）选题来源于 #p("project_source")。],font:face,size:10.5pt))}
    br()
  }
  if "abstract-en" in slots{
    {set text(font:latin-serif)
    standalone(if g("design")==true{[Design Summary]}else{[Abstract]},font:latin-serif,listed:false)
    v(12pt);slots.at("abstract-en");words([Key words: ],meta.keywords_en_list,", ",font:latin-serif)}
    br()
  }
  if seq.any(root){
    cen([目录]);v(16pt)
    show outline.entry:it=>block(above:6pt,below:0pt,{
      set text(font:if it.level==1{hei}else{face},size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
      ]))
    })
    outline(title:none,depth:3,indent:1em);br()
  }
  set page(..sheet,header:none,footer:context align(right,text(counter(page).display("1"),font:latin-serif,size:9pt)),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  show heading:it=>{
    let k=it.level
    set text(font:if k<=3{hei}else{face},size:if k==1{16pt}else{12pt},weight:if k<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(if k==1{center}else{left},block(sticky:true,inset:(left:if k>=4{2em}else{0pt}),above:if k==1{18pt}else{9pt},below:if k==1{12pt}else{9pt},it))
  }
  let parts(c)={
    let title=[];let note=none
    for x in nodes(c){
      if note!=none{note+=x}
      else if x.func()==text and x.text.contains("｜注："){
        let y=x.text.split("｜注：")
        title+=text(y.first());note=[注：#text(y.slice(1).join("｜注："))]
      }else{title+=x}
    }
    (title,note)
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption.where(kind:table):set text(font:hei,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption:it=>{
    let (title,note)=parts(it.body)
    if note==none{it}
    else{
      if it.kind==image{align(left,text(note,font:face,size:9pt));linebreak()}
      it.supplement
      if it.numbering!=none{context it.counter.display(it.numbering)}
      h(1em);title
    }
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:4pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        table(columns:(1fr,)*n,table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    block(breakable:true,above:12pt,below:12pt,{
      f
      if f.caption!=none{
        let note=parts(f.caption.body).last()
        if note!=none{align(left,text(note,font:face,size:9pt))}
      }
    })
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote(numbering:i=>context{
    let notes=query(footnote)
    let f=notes.at(i - 1,default:none)
    if f==none{"1"}else{str(notes.slice(0,i).filter(q=>q.location().page()==f.location().page()).len())}
  })
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let layout(xs,appendix:false)={
    let ch=0
    for it in xs{
      if root(it){
        if ch>0{br()}
        ch+=1;reset()
      }
      let c=calc.max(1,ch)
      let fmt=if appendix{"A1"}else{"1.1"}
      set figure(numbering:k=>numbering(fmt,c,k))
      set math.equation(numbering:k=>[(#numbering(fmt,c,k))])
      if appendix and root(it){
        let h=heading([附录 #numbering("A",c)　#it.body],numbering:none)
        let l=it.at("label",default:none)
        if l==none{h}else{[#h#l]}
      }else{it}
    }
  }
  layout(seq)
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();standalone([参考文献]);v(12pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:2em)
  }
  if not b and "acknowledgements" in slots{
    br();standalone([致谢]);v(12pt);slots.acknowledgements
  }
  if "appendix" in slots{
    br();let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{heading([附录 A],numbering:none);reset();layout(xs,appendix:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      layout((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  if not b and g("spine")==true{
    br()
    page(width:22mm,height:297mm,margin:(x:3mm,y:20mm),header:none,footer:none,numbering:none,{
      let vertical(s,n)=cen(stack(dir:ttb,spacing:2pt,..s.clusters().map(x=>text(x,font:hei,size:n,weight:"bold"))),n:n)
      let title=meta.title
      let applicant=authors.at(0,default:"")
      let dept=p("department")
      let free=244mm - 16pt * applicant.clusters().len() - 14pt * dept.clusters().len() - 20mm
      block(breakable:false,height:255mm,{
        vertical(title,calc.max(6pt,calc.min(14pt,(free / calc.max(1,title.clusters().len())) - 2pt)))
        v(1fr);vertical(applicant,14pt);v(20mm);vertical(dept,12pt)
      })
    })
  }
}
