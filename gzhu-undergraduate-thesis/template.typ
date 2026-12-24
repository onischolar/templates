#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let hide=meta.is_blind
  let priv(k)=if hide{""}else{g(k)}
  let names=if hide{()}else{meta.authors.map(x=>x.name)}
  let author=names.join("、")
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let kai=latin-serif.slice(0,-2)+zh-kai
  let spec=(paper:"a4",margin:(top:20mm,bottom:20mm,left:27mm,right:25mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let cen(body,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text([#body],font:f,size:n,weight:w)
  })
  let under(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),cen(c,n:15pt,f:kai))
  let fields=(("课题名称",meta.title),("学　　院",priv("college")),("专　　业",priv("major")),
    ("班级名称",priv("class_name")),("学生姓名",author),("学　　号",priv("student_id")),
    ("指导教师",priv("advisor")),("完成日期",priv("completed")))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:0pt,justify:true)
  page(..spec,header:none,footer:none,numbering:none,{
    v(15mm);align(center,image("wordmark.png",width:58mm))
    v(5mm);cen([本 科 毕 业 论 文（设计）],n:24pt,f:kai,w:"bold")
    v(32mm);block(inset:(left:21mm,right:15mm),grid(columns:(29mm,1fr),row-gutter:9pt,
      ..fields.map(((k,v))=>(text(k,font:kai,size:15pt),under(v))).flatten()))
    v(1fr);cen([教 务 处 制],n:15pt,f:kai);v(21mm)
  })
  set page(..spec,header:none,footer:context cen(counter(page).display("1"),n:10.5pt),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  let sub=if g("subtitle")==""{[]}else{[——#g("subtitle")]}
  let abs(k,c,f)={
    set text(font:f)
    set par(first-line-indent:0pt)
    [#text(k,font:if f==face{sans}else{f},size:14pt,weight:"bold")#h(2em)#c]
  }
  if "abstract" in slots or "abstract-en" in slots{
    cen(meta.title,n:16pt,f:sans,w:"bold")
    if sub!=[]{cen(sub,n:14pt,f:sans,w:"bold")}
    if not hide{
      v(8pt);cen((g("major"),g("class_name"),author).filter(x=>x!="").join("　"))
      if g("advisor")!=""{cen([指导教师：#g("advisor")])}
    }
    v(20pt)
    if "abstract" in slots{
      abs("摘要",slots.abstract,face)
      if meta.keywords_list.len()>0{v(23pt);abs("关键词",meta.keywords_list.join("；"),face)}
    }
    if "abstract-en" in slots{
      v(23pt);abs("ABSTRACT",slots.at("abstract-en"),latin-serif)
      if meta.keywords_en_list.len()>0{v(12pt);abs("KEYWORDS",lower(meta.keywords_en_list.join("; ")),latin-serif)}
    }
    new()
  }
  let chapter(..xs)={
    let q=xs.pos();let n=q.last()
    if g("han_numbering")!=true{numbering("1.1",..q)}
    else if q.len()==1{[#numbering("一",n)、]}
    else if q.len()==2{[（#numbering("一",n)）]}
    else if q.len()==3{[#(n).]}
    else{[(#n)]}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    let n=if l==1{16pt}else{12pt}
    let v=if l==1{22pt}else if l==2{23pt}else{11pt}
    set text(font:sans,size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if l==1{center}else{left},block(above:v,below:if l==1{22pt}else{5pt},sticky:true,it))
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:face,size:12pt)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context counter(page).at(it.element.location()).first()
    ]))
    cen([目　录],n:18pt,f:sans,w:"bold");v(23pt)
    outline(title:none,depth:3,indent:2em);new()
  }
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          align(right,text([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt));v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    for x in items{
      if is-chapter(x){
        new-chapter();restart();k+=1
        if app{
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A.1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A.1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  let section(t,c)={new();heading(t,numbering:none);c}
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
  if not hide and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if not hide and g("pledge")!=""{oni-embed-pdf-pages(g("pledge"),pages:(1,))}
}
