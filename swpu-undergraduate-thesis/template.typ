#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let spec=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let front(c)=page(..spec,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let bar(x)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(x,n:16pt,w:"bold"))
  let rows=(("学生姓名",authors.join("、")),("学　　号",p("student_id")),("教 学 院 系",p("college")),
    ("专 业 年 级",p("major")),("指导教师",p("advisor")),("职　　称",p("advisor_title")),("单　　位",p("advisor_affiliation")),
    ("辅导教师",p("mentor")),("职　　称",p("mentor_title")),("单　　位",p("mentor_affiliation")),("完成日期",p("completed")))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:10pt,leading:10pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{front({
    v(14mm);align(center,image("wordmark.jpg",width:93mm));v(12mm)
    cen([本科毕业设计（论文）],n:22pt,w:"bold");v(18mm)
    cen([题目],n:16pt,w:"bold");v(7pt);cen(meta.title,n:18pt,w:"bold");v(11mm)
    block(inset:(left:19mm,right:19mm),grid(columns:(29mm,1fr),row-gutter:6pt,
      ..rows.map(((k,v))=>(text(k,weight:"bold",size:16pt),bar(v))).flatten()))
  })}
  if not blind and g("titlepage_pdf")!=""{oni-embed-pdf-pages(g("titlepage_pdf"),pages:(1,))}
  else{front({
    v(24mm);cen([Southwest Petroleum University],n:15pt,f:latin-serif)
    v(10mm);cen([Graduation Thesis],n:15pt,f:latin-serif)
    v(22mm);cen(g("title_en"),n:16pt,f:latin-serif)
    v(26mm)
    for (k,x) in (("Grade",p("grade")),("Name",p("author_en")),("Speciality",p("major_en")),("Instructor",p("advisor_en"))){
      cen([#k: #x],n:15pt,f:latin-serif);v(7pt)
    }
    v(10mm);cen(p("college_en"),n:15pt,f:latin-serif)
    v(4mm);cen(p("completed_en"),n:15pt,f:latin-serif)
  })}
  let header=context{
    let t=if calc.odd(counter(page).get().first()){meta.title}else{[西南石油大学本科毕业设计（论文）]}
    cen(t,n:10.5pt)
  }
  let footer=context cen(counter(page).display("1"),n:10.5pt)
  let chapter(..q)=numbering("1.1",..q.pos())
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level;let n=(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:face,size:n,weight:if l < 5{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    let v=(16pt,13pt,6pt,4pt).at(l - 1,default:4pt)
    align(if it.numbering==none{center}else{left},block(above:v,below:v,sticky:true,inset:(left:if l>=5{2em}else{0pt}),it))
  }
  let sec(t,c)={new();heading(t,numbering:none);c}
  let body=nodes(slots.body)
  set page(..spec,header:none,footer:none,numbering:none)
  let kw(k,x,f,sep)=if x.len()>0{v(22pt);block({
    set par(first-line-indent:0pt);[#text(k,font:f,weight:"bold")#x.join(sep)]})}
  if "abstract" in slots{new();cen([摘　要],n:16pt,w:"bold");v(15pt)
    slots.abstract;kw("关键词：",meta.keywords_list,face,"；")
  }
  if "abstract-en" in slots{new();cen([Abstract],n:16pt,f:latin-serif);v(15pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw("Keywords: ",meta.keywords_en_list,latin-serif,"; ")
  }
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:face,size:12pt)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context counter(page).at(it.element.location()).first()
    ]))
    new();cen([目　录],n:16pt,w:"bold");v(16pt);outline(title:none,depth:3,indent:2em)
  }
  new()
  set page(..spec,header:header,header-ascent:6mm,footer:footer,footer-descent:6mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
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
          block(width:100%,inset:(bottom:5pt),align(right,text([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt)))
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
    let i=if app{items.position(is-chapter)}else{none}
    if i!=none and i>0{
      let pre=items.slice(0,i)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      items=anchor+(items.at(i),)+pre+items.slice(i+1)
    }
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
  if not blind and "acknowledgements" in slots{sec([谢　辞],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
}
