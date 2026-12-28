#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let dims=(paper:"a4",margin:(left:30mm,right:15mm,top:20mm,bottom:20mm))
  let face=(..latin-serif,..zh-serif)
  let fmt(c,n:12pt,f:face,w:"regular")=text([#c],font:f,size:n,weight:w)
  let centered(c,n:16pt,f:zh-sans,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..dims,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let pdf(k)=oni-embed-pdf-pages(p(k),pages:(1,))
  let rule=.45pt
  let field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:rule),centered(x,n:14pt,f:face,w:"regular"))
  let sign(x,w:23mm)=[#x#h(2mm)#box(width:w,line(length:100%,stroke:rule))]
  let yr=[年　月　日]
  let row(k,x)=(fmt(k),field(x))
  let ch(c)=c.func()==heading and c.depth==1
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let xs=node(slots.body)
  let enc(n)=if n <= 20{str.from-unicode(9311+n)}else{str(n)}
  let nhead(..n)={
    let a=n.pos()
    let k=a.len()
    if k==1{[#a.first()#text(".")]}else if k==5{[（#a.last()）]}else if k==6{enc(a.last())}else{numbering("1.1",..a)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,first-line-indent:(amount:2em,all:true),spacing:8pt,justify:true)
  set heading(numbering:nhead)
  show heading:x=>{
    let d=x.level
    let v=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.35em)#x.body]}
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    if d==1{block(width:100%,sticky:true,above:8pt,below:8pt,centered(v))}
    else{block(sticky:true,above:if d==2{14pt}else{8pt},below:if d==2{14pt}else{8pt},{
      if d>=3{h(1em)}
      fmt(v,n:if d==2{14pt}else{12pt},f:if d < 4{zh-sans}else{face},w:if d < 4{"bold"}else{"regular"})
    })}
  }
  let sec(t,source:none,numbering:none)=preserve-heading(source,heading(t,numbering:numbering))
  if p("cover_pdf")!=""{pdf("cover_pdf")}
  else if not blind{leaf({
    v(36mm);centered([毕　业　论　文],n:32pt);v(13pt)
    if p("cohort")!=""{centered([（#p("cohort")届）],n:17pt,f:face,w:"regular")}
    v(29mm)
    align(center,block(width:132mm,grid(columns:(36mm,1fr),row-gutter:7pt,align:left+horizon,
      ..row([题　　目],if g("subtitle")!=""{[#meta.title#linebreak()——#g("subtitle")]}else{meta.title}),
      ..row([学　　院],[数学统计学院]),..row([专　　业],p("major")),..row([年　　级],p("year")),
      ..row([学生学号],p("student_id")),..row([学生姓名],authors.join("　")),..row([指导教师],p("advisor")))))
    if p("date")!=""{v(1fr);centered(p("date"),n:14pt,f:face,w:"regular");v(16mm)}
  })}
  let form-grid(rows)=table(columns:(38mm,1fr,35mm,1fr),stroke:.45pt,align:left+horizon,inset:4pt,..rows)
  let box-area(t,b:[],high:25mm)=block(width:100%,height:high,stroke:.45pt,inset:5pt,{
    set par(first-line-indent:0pt,leading:4pt,justify:false);t
    if b!=[]{v(3pt);b}
  })
  let form-title(t)= {centered(t,n:17pt);v(8pt)}
  let student=( [论文题目], [#meta.title], [选题方向], [#p("topic_direction")],
    [学生姓名], [#authors.join("　")], [专业], [#p("major")],
    [年级、班级], [#p("year")　#p("student_class")], [指导教师], [#p("advisor")] )
  if p("tasks_pdf")!=""{pdf("tasks_pdf")}
  else if not blind and g("signed_forms")==true{leaf({
    form-title([毕业论文任务书])
    form-grid(student+([教师所学专业],[#p("advisor_major")],[职称],[#p("advisor_title")]))
    v(3pt);box-area([一、毕业论文基本要求],b:[#p("task_text")],high:42mm)
    align(right,[#sign([指导教师签名：])　#yr]);v(3pt)
    box-area([二、学生学术诚信承诺：],high:47mm,b:[
      郑重承诺：本论文在选题、写作、修订完稿过程中将保守学术诚信之要，由本人在指导教师指导下独立完成；论文所使用的相关资料、数据、观点等均真实可靠，凡论文引用他人观点、材料均将注明出处，保证不剽窃或不正当引用他人学术成果。如有违反上述内容者，本人愿承担一切后果。
    ])
    align(right,[#sign([学生签名：])　#yr]);v(3pt)
    box-area([三、毕业论文合作者及分工：],high:23mm,b:[#p("partners")]);v(3pt)
    [四、毕业论文进度安排]
    table(columns:(27mm,1fr,38mm,38mm),stroke:.45pt,align:center,inset:4pt,
      [阶段],[各阶段内容],[起止时间],[指导教师检查签名],
      ..if p("schedule")!=""{p("schedule").split("\n").enumerate().map(((i,s))=>([第#(i + 1)阶段],s,[],[])).flatten()}else{([],[],[],[],[],[],[],[])})
  })}
  if p("proposal_pdf")!=""{pdf("proposal_pdf")}
  else if not blind and g("signed_forms")==true{leaf({
    form-title([毕业论文开题报告]);form-grid(student);v(4pt)
    for (i,k) in ([一、选题的来源、目的、意义和基本内容],[二、国内外研究综述],[三、参考文献],[四、指导教师意见],[五、学院毕业论文领导小组审核意见]).enumerate(){
      box-area(k,high:if i>=3{27mm}else{36mm})
      if i>=3{align(right,[#sign(if i==3{[指导教师签名：]}else{[领导小组组长签名：]})　#yr])}
      v(3pt)
    }
  })}
  if p("supervision_pdf")!=""{pdf("supervision_pdf")}
  else if not blind and g("signed_forms")==true{leaf({
    form-title([毕业论文教师指导情况]);form-grid(student);v(4pt)
    for q in ([一、对论文选题及写作纲要的指导意见],[二、对论文初稿的指导意见],[三、对论文修订稿的指导意见],[四、对学生文献收集、分析及运用能力的综合评价]){
      box-area(q,high:38mm);align(right,[#sign([指导教师签名：])　#yr]);v(3pt)
    }
  })}
  if p("assessment_pdf")!=""{pdf("assessment_pdf")}
  else if not blind and g("signed_forms")==true{leaf({
    form-title([毕业论文评价表])
    for (i,q) in ([指导教师评语：],[评阅人评语：],[学科答辩小组评语：],[学院答辩领导小组意见：]).enumerate(){
      box-area(q,high:37mm)
      align(right,[#if i < 3{sign([成绩：])}　#sign(if i==2{[答辩小组组长签名：]}else{[签名：]})　#yr]);v(4pt)
    }
    table(columns:(1fr,1fr,1fr,1fr),stroke:.45pt,align:center,inset:5pt,
      [指导教师（占30%）],[评阅人（占30%）],[答辩小组（占40%）],[最终成绩],[],[],[],[])
  })}
  let header=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:1.2pt),{
    set text(font:face,size:10.5pt)
    grid(columns:(1fr,1fr),align:(left,right),[数学统计学院],[宁夏大学本科毕业论文])
  })
  set page(..dims,header:none,footer:none,numbering:none)
  if "abstract" in slots{
    centered([摘　要],n:15pt);v(14pt);set text(size:14pt);slots.abstract
    if meta.keywords_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#fmt([关键词：],n:14pt,f:zh-sans,w:"bold")#meta.keywords_list.join("；")]})}
    new()
  }
  if "abstract-en" in slots{
    centered([Abstract],n:15pt,f:latin-serif);v(14pt);set text(font:latin-serif,lang:"en",size:14pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#strong([Key words:]) #meta.keywords_en_list.join("; ")]})}
    new()
  }
  set page(..dims,header:header,header-ascent:5mm,footer:none,numbering:none)
  if xs.any(ch){
    centered([目　录]);v(19pt)
    show outline.entry:it=>{
      let dest=it.element.location()
      link(dest,it.indented(it.prefix(),[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering("1",..counter(page).at(dest))
      ]))
    }
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    outline(title:none,depth:3,indent:.5em)
    new()
  }
  if g("symbols")!=""{centered([符号说明]);for s in g("symbols").split("\n"){par(s)};new()}
  let folio=context centered(counter(page).display("1"),n:9pt,f:latin-serif,w:"regular")
  set page(..dims,header:{counter(footnote).update(0);header},header-ascent:5mm,footer:folio,footer-descent:6mm,numbering:none)
  counter(page).update(1)
  show regex("。"):". "
  set figure(gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:zh-kai)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):f=>align(center,block(width:88%,f))
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    show figure.caption:set text(font:zh-sans,weight:"bold")
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),align(right,fmt([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:zh-sans)))
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.6pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    };f
  }
  let indexes(s)=s.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let group(s,id)={
    counter(math.equation.where(block:true)).update(0)
    set heading(numbering:"1.1")
    set math.equation(supplement:[式],numbering:j=>"("+str(id)+"-"+str(j)+")",number-align:right)
    for x in s{x}
  }
  let i=indexes(xs)
  if i.len()==0{group(xs,1)}
  else{
    for x in xs.slice(0,i.first()){x}
    for (n,k) in i.enumerate(){if n>0{new()};group(xs.slice(k,i.at(n + 1,default:xs.len())),n + 1)}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:0pt)
  }
  if not blind and "acknowledgements" in slots{new();sec([谢　辞]);slots.acknowledgements}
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
  if "appendix" in slots{new();render-appendix(slots.appendix)}
}
