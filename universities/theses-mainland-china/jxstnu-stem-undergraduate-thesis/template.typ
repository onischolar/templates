#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)={let a=meta.at(k,default:"");if a==none{""}else{a}}
  let s(k)=slots.at(k,default:[])
  let title=m("title")
  let name=m("author")
  let blind=m("is_blind")==true
  let br()=pagebreak(weak:true)
  let nil(v)={set par(first-line-indent:0pt,justify:false);v}
  let mid(v)=align(center,nil(v))
  let kai(v,size:14pt,bold:false)=text(font:zh-kai,size:size,weight:if bold{"bold"}else{"regular"},v)
  let strong(v,size:16pt)=text(font:zh-serif,size:size,weight:"bold",v)
  set document(title:title,author:if blind or name==""{()}else{(name,)})
  set text(size:12pt,font:zh-serif,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  set page(paper:"a4",margin:20mm,header:none,footer:none)
  show raw.where(block:true): oni-raw-block
  let signature(k)=if m(k)!=""{box(image("/"+m(k).trim("/",at:start),alt:"毕业论文（设计）作者签名"))}else{box(baseline:1pt,line(length:120pt,stroke:.5pt))}
  let cover(inner:false) = page(margin:(left:43.3mm,right:31mm,top:0pt,bottom:0pt))[
    #set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    #if inner [
      #v(62pt)
      #align(right,text(size:12pt)[成　绩：#m("grade_result")])
      #v(85pt)
      #move(dx:-66pt,block(width:170mm,mid(text(font:zh-kai,size:42pt,weight:"bold",tracking:7.5pt,[江西科技师范大学]))))
      #v(25pt)
      #move(dx:-17.4pt,block(width:100%,mid(kai([毕业论文（设计）],size:36pt,bold:true))))
      #v(133pt)
    ]else[
      #v(151.8pt)
      #move(dx:-17.4pt,block(width:100%,mid(image("assets/cover-wordmark.png",alt:"江西科技师范大学校徽及中英文校名",width:140.2mm,height:26.6mm,fit:"stretch"))))
      #v(87pt)
      #move(dx:-17.4pt,block(width:100%,mid(kai([本科生毕业论文（设计）],size:26pt,bold:true))))
      #v(134.5pt)
    ]
    #let field(x)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2.3pt),mid(kai([#x])))
    #let names=(([题目（中文）：],title),([　　（外文）：],m("title_en")),([学　　院：],m("school")),
      ([年级专业：],[#m("cohort")　#m("major")]),([学生姓名：],name),([指导教师：],m("supervisor")))
    #context{
      let available=309pt
      let rows=names.enumerate().map(((i,r))=>{
        let side=if i==4{[学号：]}else{[职称：]}
        let other=if i==4{m("student_id")}else{m("supervisor_rank")}
        let f=if i>=4{
          grid(columns:(1.05fr,42pt,.95fr),column-gutter:4pt,field(r.at(1)),kai(side,bold:true),field(other))
        }else{field(r.at(1))}
        let row=grid(columns:(94pt,1fr),column-gutter:4pt,align:(right+top,left+top),kai(r.first(),bold:true),f)
        (row,measure(block(width:available,row)).height+4pt)
      })
      let extra=rows.map(r=>calc.max(0pt,r.last()-24pt)).sum()
      let regular=calc.max(25pt,30.5pt-extra/6)
      for r in rows{block(width:available,height:calc.max(r.last(),regular),r.first())}
    }
    #v(1fr)
    #move(dx:-17.4pt,block(width:100%,mid(kai([#m("date_year") 年　　#m("date_month") 月],bold:true))))
    #v(if inner{94pt}else{87pt})
  ]
  if not blind{
    cover()
    cover(inner:true)
    page[
      #mid(strong([毕业论文（设计）诚信声明],size:24pt))
      #v(33pt)
      #set text(size:14pt)
      #set par(first-line-indent:(amount:2em,all:true),leading:17.2pt,spacing:17.2pt)
      本人郑重声明：

      所呈交的毕业论文（设计）《#title》是本人在指导教师的指导下，独立研究、写作的成果。除文中已经注明引用的内容外，本论文（设计）不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。

      本声明的法律结果由本人独自承担。

      #v(58pt)
      #align(right,nil([毕业论文（设计）作者签名：#signature("integrity_signature")]))
      #v(12pt)
      #align(right,nil(if m("integrity_date")==""{[年　　月　　日]}else{[#m("integrity_date")]}))
    ]
  }
  let roman=<jxstnu-front>
  let bodymark=<jxstnu-body>
  let foot()=context{
    let end=query(bodymark)
    let first=query(roman)
    let here-p=here().page()
    if end.len()>0 and here-p>=end.first().location().page(){
      move(dy:10pt,block(width:100%,mid(text(font:latin-serif,size:10.5pt,str(here-p - end.first().location().page()+1)))))
    }else if first.len()>0 and here-p>=first.first().location().page(){
      move(dy:10pt,block(width:100%,mid(text(font:latin-serif,size:10.5pt,numbering("I",here-p - first.first().location().page()+1)))))
    }
  }
  let head()=context{
    let hist=query(<jxstnu-running>).filter(x=>x.location().page() <= here().page())
    if hist.len()>0{
      let caption=hist.last().value
      let en=caption==[Abstract]
      place(top,dy:if en{42.8pt}else{43.8pt},block(width:100%,mid(text(size:10.5pt,caption))))
      place(top+left,dx:-1.5pt,dy:if en{55.95pt}else{55.95pt},line(length:100%+3pt,stroke:.5pt))
    }
  }
  let run(x)=[#metadata(x)<jxstnu-running>]
  set page(header:head(),header-ascent:0pt,footer-descent:0pt,footer:foot())
  [#metadata(none)#roman]
  let summ(k,key,lab,words,en:false)={
    if s(k) not in ([],none){
      let w=m(key)
      set text(font:if en{latin-serif}else{zh-serif})
      run(lab)
      v(17pt)
      mid(text(size:16pt,weight:"bold",lab))
      v(16pt)
      s(k)
      if w!=""{
        let list=if ";" in w or "；" in w {w}else{w.split(", ").join(if en{"; "}else{"；"})}
        v(7pt)
        [#text(weight:"bold",words)#list]
      }
      br()
    }
  }
  summ("abstract","keywords",[摘要],[关键词：])
  summ("abstract-en","keywords_en",[Abstract],[Key Words: ],en:true)
  if m("toc")!=false{
    run([目录])
    v(18.1pt)
    mid(strong([目录],size:15pt))
    v(7pt)
    set par(first-line-indent:0pt,justify:false,leading:7.4pt,spacing:7.4pt)
    show outline.entry:e=>context{
      let item=e.element
      let at=item.location()
      let first=query(bodymark).first().location().page()
      let n=if item.numbering==none{[]}else{numbering(item.numbering,..counter(heading).at(at))+h(1em)}
      let label=[#n#item.body]
      if item.depth==1{label=strong(label,size:12pt)}
      block(width:100%,nil(link(at,[#h((item.depth - 1)*21pt)#label#box(width:1fr,repeat(text(font:latin-serif,size:10.5pt)[.],gap:.4pt))#(at.page()-first+1)])))
    }
    outline(title:none,depth:3)
    br()
  }
  [#metadata(none)#bodymark]
  let numbering-law(..ns)={
    let a=ns.pos()
    if a.len()==1{numbering("第一章",a.first())}
    else{a.map(str).join(".")}
  }
  set heading(numbering:numbering-law)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):it=>context{
    let pfx=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))+h(1em)}
    run(pfx+it.body)
    v(18.3pt,weak:false)
    mid(it)
    v(6pt)
  }
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:6pt)
  set table(stroke:(x,y)=>(top:if y==0 {1.25pt}else{none},bottom:if y==0{.5pt}else{none}),align:center+horizon)
  show table:it=>block(breakable:true,stroke:(bottom:1.25pt),it)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(leading:9.5pt,spacing:9.5pt,first-line-indent:0pt)
  set math.equation(number-align:right+horizon)
  set footnote.entry(separator:line(length:25%,stroke:.4pt),clearance:8pt,gap:5pt)
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt)
  let body=s("body")
  let flow(xs)=if xs.len()>0{context{
    let ch=counter(heading).get().first()
    let n(i)=str(ch)+"."+str(i)
    show figure.where(kind:image):set figure(numbering:n,supplement:[图])
    show figure.where(kind:table):set figure(numbering:n,supplement:[表])
    set math.equation(numbering:i=>[(#n(i))],supplement:[式])
    xs.join()
  }}
  let saved=();let used=false
  for x in if body.func()==[].func(){body.children}else{(body,)}{
    if x.func()==heading and x.at("depth",default:1)==1{
      if used or saved.len()>0{flow(saved);br()}
      used=true
      saved=()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      x
    }else{saved.push(x)}
  }
  flow(saved)
  let end(title,x)={
    br()
    show heading.where(level:1):set text(size:14pt)
    heading(numbering:none,title)
    x
  }
  if s("bibliography") not in ([],none){
    end([参考文献],nil(render-bib(s("bibliography"),size:10.5pt,entry-spacing:9.5pt)))
  }
  if s("appendix") not in ([],none){end([附录],{show heading:set heading(numbering:none,outlined:false);s("appendix")})}
  if not blind and s("acknowledgements") not in ([],none){end([致谢],s("acknowledgements"))}
}
