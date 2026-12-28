#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let blind=meta.is_blind
  let s(k)=slots.at(k,default:[])
  let p(k)=if blind{""}else{meta.at(k,default:"")}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let face=zh-serif
  let label=[新疆大学本科毕业论文（设计）]
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  let next()=pagebreak(weak:true)
  let head=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,text(label,font:face,size:9pt)))
  let fol(form)=context if query(<xju-under-end>).at(0,default:none)==none or here().page() < query(<xju-under-end>).first().location().page(){
    align(center,text(counter(page).display(form),font:latin-serif,size:10.5pt))
  }
  let fmt(body,fs:12pt,font:face,weight:"regular")=text(body,size:fs,font:font,weight:weight)
  let center-line(body,fs:16pt,font:zh-sans,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,fmt(body,fs:fs,font:font,weight:weight))
  })
  let title(body,font:zh-sans)={
    v(48pt);center-line(body,font:font);v(32pt)
  }
  let raw(c)=page(..sheet,header:head,header-ascent:10mm,footer:none,numbering:none,c)
  let row(a,b)=(fmt(a,fs:14pt,font:zh-kai,weight:"bold"),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),center-line(b,fs:14pt,font:zh-kai)))
  let footer-grid(..v)=grid(columns:(1fr,1fr),row-gutter:4pt,..v.pos())
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    raw({
      set par(first-line-indent:0pt,spacing:0pt,leading:5pt)
      v(23pt); center-line([新疆大学本科毕业论文（设计）],fs:24pt)
      v(37pt);align(center,image("school-mark.png",width:103mm));v(65pt)
      align(center,block(width:118mm,grid(columns:(31mm,1fr),column-gutter:4pt,row-gutter:13pt,align:left+horizon,
        ..(( [论文题目：],meta.title),([学生姓名：],name),([学　号：],p("student_id")),([所属院系：],p("department")),([专　业：],p("major")),([班　级：],p("class_name")),([指导老师：],p("advisor")),([日　期：],p("date"))).map(((a,b))=>row(a,b)).flatten())))
    })
  }
  set page(..sheet,header:head,header-ascent:10mm,footer:fol("I"),footer-descent:4mm,numbering:none)
  counter(page).update(1)
  if not blind{
    if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
    else{
      title([声　　明])
      text(size:14pt)[本人郑重声明，本论文是在导师的指导下独立完成，除加注和致谢外，文中不包含他人所发表或撰写的成果。本人拥有自主知识产权，没有抄袭、剽窃他人成果，对于参考的文献已经加注并表示感谢。若有不实之处，本人愿意承担相关法律责任。]
      v(42pt);align(right,[作者签名：　　　　　　　　　#linebreak()签字日期：　　年　　月　　日])
      next()
    }
    if p("task_pdf")!=""{oni-embed-pdf-pages(p("task_pdf"),pages:(1,))}
    else{
      v(8pt);center-line([新 疆 大 学],fs:18pt)
      v(8pt);center-line([本科毕业论文（设计）任务书#if p("cohort")!=""{[（#p("cohort")届）]}],fs:16pt)
      v(19pt)
      {
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
        footer-grid([学院：#p("department")],[班级：#p("class_name")],[姓名：#name],[])
        block[毕业论文（设计）题目：#meta.title]
        block[毕业设计（论文）工作自　#p("work_begin")　起至　#p("work_end")　止]
        block[毕业设计（论文）题目的目的及意义]; s("task-goals"); v(1fr)
        block[毕业设计（论文）的主要工作任务]; s("task-work"); v(1fr)
        footer-grid([指导教师：#p("advisor")],[教研室（系）主任：#p("department_chair")],[学生签名：],[接受任务日期：#p("assignment_date")])
      }
      next()
    }
  }
  if "abstract" in slots{
    title([摘　　要]); s("abstract")
    if meta.keywords_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[#strong[关 键 词：]#meta.keywords_list.join("；")]})}
    next()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([ABSTRACT],font:latin-serif); s("abstract-en")
    if meta.keywords_en_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")]})}
    next()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch(n)=n.func()==heading and n.depth==1
  let humanities=meta.at("humanities_numbering",default:false)
  let num(..arg)={
    let n=arg.pos(); let k=n.len(); let a=n.last()
    if k>=4{numbering(("（1）","①","A.","a.").at(k - 4,default:"(1)"),a)}
    else if humanities{numbering(("一、","（一）","1.").at(k - 1),a)}
    else{numbering("1.1",..n)}
  }
  let body=kids(slots.body)
  let app-index=counter("xju-ug-appendix")
  let toc-line(e)=link(e.element.location(),e.indented(e.prefix(),[ #e.body() #box(width:1fr,e.fill) #e.page()]))
  if body.any(ch){
    title([目　　录])
    {
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show outline.entry:toc-line
      outline(title:none,depth:3,indent:12pt)
    }
    next()
  }
  set page(..sheet,header:head,header-ascent:10mm,footer:fol("1"),footer-descent:4mm,numbering:"1")
  counter(page).update(1)
  set heading(numbering:num)
  show heading:it=>context{
    let fs=(16pt,15pt,14pt,12pt).at(it.level - 1,default:12pt)
    let pre=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.65em)]}else{[]}
    let c=[#pre#it.body]
    if it.level==1{v(48pt);block(sticky:true,below:32pt,center-line(c,fs:fs,font:face,weight:"regular"))}
    else{
      set par(first-line-indent:0pt,leading:calc.max(0pt,21pt - fs),spacing:calc.max(0pt,21pt - fs))
      block(sticky:true,above:if it.level==2{21pt}else{10.5pt},below:if it.level==2{10.5pt}else{0pt},pad(left:if it.level==3{2 * fs}else{0pt},fmt(c,fs:fs)))
    }
  }
  let end(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let fig-num(n)={
    let a=app-index.get().first()
    let k=counter(heading).get().first()
    if a>0{[附录 #(a)-#n]}else{[#calc.max(1,k)-#n]}
  }
  let own(kind)=figure.where(kind:kind)
  let reset-items()={for k in (image,table){counter(own(k)).update(0)};counter(math.equation.where(block:true)).update(0)}
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set figure.caption(separator:h(1em))
  set math.equation(numbering:n=>[（#fig-num(n)）],supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(leading:5pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:table):fg=>{
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:head.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none{
          center-line([表 #numbering(fg.numbering,..counter(own(table)).at(fg.location()))（续）#fg.caption.body],fs:10.5pt,font:face);v(5pt,weak:false)
        })
        table(columns:t.columns,table.header(cont,table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    fg
  }
  show footnote.entry:set text(font:face,size:9pt)
  let starts=body.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
  if starts.len()==0{slots.body}
  else{
    for x in body.slice(0,starts.first()){x}
    for (i,k) in starts.enumerate(){
      if i>0 or k>0{next()}
      reset-items()
      for x in body.slice(k,starts.at(i + 1,default:body.len())){x}
    }
  }
  if slots.bibliography not in (none,[],[ ]){next();end([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  if not blind and "acknowledgements" in slots{next();end([致　　谢]);s("acknowledgements")}
  if ("appendix","translation","review-adviser","review-reader","review-committee").any(k=>k in slots){
    next()
    [#metadata(none)<xju-under-end>]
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
    if "appendix" in slots{render-appendix(slots.appendix)}
    if "translation" in slots{next();end([外文译文]);s("translation")}
    if not blind{
      for (k,t) in (("review-adviser",[指导教师评议书]),("review-reader",[评阅教师评议书]),("review-committee",[答辩委员会（小组）评议书])){
        if k in slots{next();end(t,listed:false);s(k)}
      }
    }
  }
}
