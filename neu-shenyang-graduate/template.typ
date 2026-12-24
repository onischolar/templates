#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(x:25mm,y:25mm)
  let sheet=(paper:"a4",margin:margin)
  let jacket=(left:28mm,right:26mm,top:19.2mm,bottom:25.4mm)
  let inner=(x:30mm,y:25.4mm)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let single=meta.at("single_sided",default:false)
  let phd=meta.at("doctoral",default:false)
  let review=anonymous or meta.at("review_cover",default:false)
  let level=if phd{"博士"}else{"硕士"}
  let deg=level+"学位论文"
  let degree-en=if phd{"DOCTORAL DISSERTATION"}else{"THESIS FOR MASTER'S DEGREE"}
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{[第 #xs.pos().first() 章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(body,size:n,font:font,weight:w)
  })
  let leaf(c,m:inner,f:none)=page(paper:"a4",margin:m,header:none,footer:f,footer-descent:5.3mm,numbering:none,c)
  let back()=if not single{leaf(box(width:0pt,height:0pt))}
  let fields(rows,n:14pt,gap:8pt)={
    let entries=rows.filter(x=>x.last()!="")
    if entries.len()>0{
      set text(size:n)
      set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
      grid(columns:(10em,1fr),row-gutter:gap,column-gutter:4pt,
        ..entries.map(((k,v))=>(k,[#v])).flatten())
    }
  }
  let on-body(loc)={
    let start=query(<neu-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let filler(p)=not single and query(<neu-recto-end>).any(x=>x.location().page()==p - 1) and not query(<neu-recto-start>).any(x=>x.location().page()==p)
  let folio=context if not filler(here().page()){cen([－#counter(page).display(fmt(here()))－],n:12pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:10pt,justify:true)
  leaf({
    v(24pt)
    if not anonymous{align(center,grid(columns:(37mm,18mm,35mm),align:center+horizon,
      image("neu_title.jpg",width:35mm,height:10mm,fit:"stretch"),
      image("neu_logo.jpg",width:16mm,height:16mm,fit:"stretch"),
      cen([NORTHEASTERN\ UNIVERSITY],n:12pt,font:latin-serif,w:"bold")))}else{v(16mm)}
    v(1fr);cen(deg,n:54pt,font:zh-serif,w:"bold")
    v(13pt);cen(degree-en,n:22pt,font:latin-serif)
    v(1fr)
    block({set par(first-line-indent:0pt,justify:false);text([论文题目　#meta.title],size:16pt,weight:if review{"regular"}else{"bold"})})
    v(1fr)
    if review{
      fields((("所学专业：",g("major")),("研究方向：",g("research")),("论文编号：",g("thesis_no")),("论文完成时间：",g("date"))),n:16pt)
    }else{
      fields((("作　者",author),("学　号",p("student_id")),("学　院",p("department")),
        ("专　业",g("major")),("指导教师",p("advisor"))),n:16pt,gap:13pt)
      v(24pt);cen(g("date"),n:16pt)
    }
    v(.5fr)
  },m:jacket)
  back()
  if not anonymous{
    leaf({
      fields((("分类号",g("class_code")),("密级",g("classification")),("UDC",g("udc"))))
      v(1fr);cen(deg,n:22pt,font:zh-serif)
      v(1fr);cen(meta.title,n:18pt,font:zh-sans)
      v(1fr)
      fields((("作者姓名：",author),("作者学号：",p("student_id")),("指导教师：",p("advisor")),("",p("advisor_affiliation")),
        ("申请学位级别：",level),("学科类别：",g("degree_type")),("所学专业：",g("major")),("论文提交日期：",p("submit")),
        ("论文答辩日期：",p("defend")),("学位授予日期：",p("award")),("答辩委员会主席：",p("chair"))))
      v(1fr);cen([东　北　大　学],n:14pt);v(14pt);cen(g("date"),n:14pt);v(1fr)
    });back()
    leaf({
      if g("major_en")!=""{text([#(if phd{"A Dissertation in"}else{"A Thesis in"}) #g("major_en")],weight:"bold",size:14pt)}
      v(1fr);cen(g("title_en"),n:22pt,font:latin-serif,w:"bold")
      v(1fr);if p("student_en")!=""{cen([by #p("student_en")],n:14pt,font:latin-serif)}
      v(.8fr);if p("advisor_en")!=""{cen([Supervisor: #p("advisor_en")],n:14pt,font:latin-serif)}
      v(2.2fr);cen([Northeastern University],n:16pt,font:latin-serif,w:"bold")
      v(8pt);cen(g("date_en"),n:16pt,font:latin-serif,w:"bold");v(1fr)
    });back()
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      set text(size:14pt)
      set par(leading:8pt,spacing:8pt)
      cen([独创性声明],n:22pt,font:zh-sans)
      v(16pt)
      [本人声明，所呈交的学位论文是在导师的指导下完成的。论文中取得的研究成果除加以标注和致谢的地方外，不包含其他人己经发表或撰写过的研究成果，也不包括本人为获得其他学位而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均己在论文中作了明确的说明并表示谢意。]
      v(15pt);align(right,[学位论文作者签名：　　　　　签字日期：　　　　　])
      v(25pt);cen([学位论文版权使用授权书],n:22pt,font:zh-sans);v(16pt)
      [本学位论文作者和指导教师完全了解东北大学有关保留、使用学位论文的规定:即学校有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人同意东北大学可以将学位论文的全部或部分内容编入有关数据库进行检索、交流。]
      v(10pt)
      [作者和导师同意网上交流的时间为作者获得学位后:]
      align(center,[半年 □　　　一年 □　　　一年半 □　　　两年 □])
      v(16pt)
      grid(columns:(1fr,1fr),row-gutter:9pt,[学位论文作者签名：],[导师签名：],[签字日期：],[签字日期：])
    },m:margin,f:cen([－I－],n:12pt))}
    back()
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(22pt,16pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:(0pt,8pt,7pt,6pt).at(l - 1,default:6pt),below:(22pt,8pt,7pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  let header=context if not filler(here().page()){
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let here-title=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    let title=if here-title==none{[]}else if here-title.numbering==none{here-title.body}else{
      [#numbering(here-title.numbering,..counter(heading).at(here-title.location()))　#here-title.body]
    }
    cen(title,n:10.5pt,font:zh-kai);line(length:100%,stroke:.8pt)
  }
  let recto()=if single{pagebreak(weak:true)}else{
    [#metadata(none)<neu-recto-end>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<neu-recto-start>]
  }
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(5mm)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:9mm,footer:folio,footer-descent:5.3mm,numbering:none)
  counter(page).update(if anonymous{1}else if single{2}else{3})
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      title([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
    if body.any(root){
      title([插图索引],outline(title:none,target:figure.where(kind:image)))
      title([表格索引],outline(title:none,target:figure.where(kind:table)))
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<neu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{title([附　录],[]);reset();series(xs,appendix:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  if "acknowledgements" in slots{title([致　谢],if anonymous{[]}else{slots.acknowledgements})}
  if "publications" in slots or "biography" in slots or "achievements-blind" in slots{
    let t=if phd{[攻读博士学位期间取得的学术成果]}else{[攻读学位期间发表的论著、获奖情况及发明专利等项]}
    title(t,{
      if anonymous{slots.at("achievements-blind",default:[])}
      else{
        if "biography" in slots{heading([个人简历],level:2,numbering:none,outlined:false);slots.biography}
        slots.at("publications",default:[])
      }
    })
  }
}
