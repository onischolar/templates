#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],[ ],none,"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let en=m("title_en")
  let h-doc=[南昌航空大学学士学位论文]
  let zh-lab=[摘要：]
  let en-lab=[Abstract:]
  let margins=(left:35mm,right:25mm,top:25mm,bottom:25mm)
  let body-leading=10pt
  let br()=pagebreak(weak:true)
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let cn(x,size:12pt,weight:"regular",font:zh-serif)=text(x,size:size,font:font+latin-serif,weight:weight)
  let h1(x)=cn(x,size:15pt,weight:"bold")
  let mark(l)=[#metadata(none)#l]
  let z=<nchu-cnsum>
  let e=<nchu-ensum>
  let fm=<nchu-first>
  let bm=<nchu-main>
  let indent=2em
  set document(title:title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:indent,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  let degree=m("track",default:"degree")!="ordinary"
  let nchu-word(w)=image("nchu-wordmark.png",width:w,alt:"南昌航空大学")
  let named-sign(l)=[#h(21pt)#l#h(178pt) 日期：]
  let college=[职业与继续教育学院]
  if not blind{
    page(margin:(..margins,top:125.45pt,bottom:118pt))[
      #set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      #place(top+left,dx:43.7pt,image("nchu-emblem.jpg",width:90pt,height:83.15pt,fit:"stretch",alt:"南昌航空大学校徽"))
      #place(top+left,dx:142.7pt,dy:23.4pt,image("nchu-wordmark.png",width:219pt,height:43.5pt,fit:"stretch",alt:"南昌航空大学"))
      #v(143.6pt)
      #mid(cn([毕业设计（论文）],size:36pt,weight:"bold"))
      #v(63.4pt)
      #v(1fr)
      #let field(label,value,bold:false)=grid(columns:(109pt,1fr),align:(left+top,left+top),
        cn(label,size:16pt,font:zh-sans,weight:if bold{"bold"}else{"regular"}),
        block(width:100%,stroke:(bottom:.5pt),clear(cn(value,size:15pt))))
      #pad(left:13.8pt,right:86pt)[
        #field([题　　目：],title,bold:true)
      ]
      #v(3fr)
      #pad(left:13.8pt,right:86pt)[
        #for (i,(lab,val)) in (([学　　院：],college),([专业名称：],m("major")),([班级学号：],str(m("student_id"))),([学生姓名：],names.join("、")),([指导教师：],m("supervisor"))).enumerate(){
          field(lab,val)
          if i < 4{v(14pt)}
        }
      ]
      #v(69.8pt)
      #mid(cn(if has(m("completion_date")){m("completion_date")}else{[　　年　月]},size:16pt,font:zh-sans))
    ]
    let show-task=degree or m("task_book",default:false)==true
    if show-task{
      let lines(y)=for i in range(y){block(width:100%,height:25.5pt,above:0pt,below:0pt,stroke:(bottom:.45pt))}
      let section(l,body,blank:0)={
        clear(cn(l,font:zh-kai,size:12pt,weight:"bold"))
        v(5pt)
        if has(body){
          set text(font:zh-kai,size:12pt)
          set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
          body
          if blank>0{lines(calc.min(2,blank))}
        }else{lines(blank)}
      }
      page(margin:(top:86.5pt,bottom:55pt,left:27mm,right:23mm))[
        #mid(nchu-word(165.75pt))
        #v(20pt)
        #mid(cn([毕业设计（论文）任务书],size:27pt,weight:"bold"))
        #v(34pt)
        #section([I、毕业设计（论文）题目：],title,blank:3)
        #v(13pt)
        #section([II、毕业设计（论文）使用的原始资料（数据）及设计技术要求：],m("task_requirements"),blank:7)
        #v(13pt)
        #section([III、毕业设计（论文）工作内容及进度安排：],m("task_schedule"),blank:7)
      ]
      page(margin:(top:65pt,bottom:55pt,left:27mm,right:23mm))[
        #section([Ⅳ、主要参考资料：（5–7 篇为宜）：],m("task_references"),blank:10)
        #v(24pt)
        #clear(cn([#college　　#m("major")　专业　　#str(m("student_id"))　学号],font:zh-kai))
        #v(46pt)
        #clear(cn([学生（签名）：],font:zh-kai))
        #v(36pt)
        #clear(cn([日期：自　　年　月　日至　　年　月　日],font:zh-kai))
        #v(36pt)
        #clear(cn([指导教师（签名）：],font:zh-kai))
        #v(35pt)
        #clear(cn([附注：任务书应该附在已完成的毕业设计说明书首页。],font:zh-kai))
      ]
    }
    if degree or m("ordinary_originality",default:false)==true{
      page(margin:(top:94pt,bottom:65pt,left:25mm,right:25mm))[
        #mid(nchu-word(149pt))
        #v(7pt)
        #mid(cn([学士学位论文原创性声明],size:16pt,weight:"bold"))
        #v(27pt)
        本人声明，所呈交的论文是本人在导师的指导下独立完成的研究成果。除了文中特别加以标注引用的内容外，本论文不包含法律意义上已属于他人的任何形式的研究成果也不包含本人已用于其他学位申请的论文或成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式表明。坚决杜绝论文买卖、代写、抄袭、剽窃等不良现象，确保毕业设计（论文）质量。本人完全意识到本声明的法律后果由本人承担。
        #v(24pt)
        #clear(named-sign([作者签名：]))
        #v(22pt)
        #clear(named-sign([导师签名：]))
        #v(94pt)
        #mid(cn([学位论文版权使用授权书],size:16pt,weight:"bold"))
        #v(16pt)
        本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南昌航空大学可以将本论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。
        #v(25pt)
        #clear(named-sign([作者签名：]))
        #v(31pt)
        #clear(named-sign([导师签名：]))
      ]
    }
  }
  let phase(p)=context{
    let body=query(bm).first().location().page()
    if p>=body{str(p - body + 1)}else{""}
  }
  set page(header-ascent:0pt,footer-descent:0pt,
    header:context{if here().page()>=query(bm).first().location().page(){
      place(top,dy:43pt,block(width:100%,mid(cn(h-doc,size:10.5pt))))
    }},
    footer:place(bottom,dy:-43pt,context{block(width:100%,mid(text(phase(here().page()),font:latin-serif,size:9pt)))})
  )
  mark(fm)
  let abs(k,l,label,key,anchor,english:false)={
    if has(s(k)){
      mark(anchor)
      v(10pt)
      let f=if english{latin-serif}else{zh-kai}
      if (if english{has(en)}else{has(title)}) {
        mid(cn(if english{en}else{title},font:if english{latin-serif}else{zh-sans},size:16pt,weight:"bold"))
      }
      v(12pt)
      if not blind{
        pad(left:72pt,clear([
          #cn(if english{[Student name: ]}else{[学生姓名：]})#cn(names.join("、"),font:f)
          #h(10pt)#cn(if english{[Student number: ]}else{[学号：]})#cn(str(m("student_id")),font:f)
          #parbreak()
          #cn(if english{[Supervisor: ]}else{[指导老师：]})#cn(m("supervisor"),font:f)
        ]))
        v(10pt)
      }
      {
        set text(font:f)
        [#cn(l,size:14pt,font:if english{latin-serif}else{zh-sans},weight:"bold")#s(k)]
      }
      if has(m(key)){
        let words=m(key).replace(regex("[,，;；]\s*"),if english{"; "}else{"　"})
        v(12pt)
        clear([#cn(label,font:if english{latin-serif}else{zh-sans},weight:"bold")#text(words,font:f)])
      }
      if not blind{
        v(32pt)
        align(right,clear(cn(if english{[Supervisor signature:　　　　　　]}else{[指导老师签名：　　　　　　　]},font:if english{latin-serif}else{zh-sans},weight:"bold")))
      }
      br()
    }
  }
  abs("abstract",zh-lab,[关键词：],"keywords",z)
  abs("abstract-en",en-lab,[Key words: ],"keywords_en",e,english:true)
  let folio(loc)={
    let p=loc.page()
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p >= b{str(p - b + 1)}else{""}
  }
  let toc-entry(loc,content,inset:0pt)=clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)]))
  let toc-line(loc,content,inset:0pt)=block(width:100%,above:0pt,below:0pt,
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),
      clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)])),box(width:0pt,height:22pt)))
  let china(..nums)={
    let ns=nums.pos()
    if ns.len()==1 {[第 #ns.first() 章]}else if ns.len() <= 3{ns.map(str).join(".")}else if ns.len()==4{[#(ns.last())、]}else if ns.len()==5{[（#(ns.last())）]}else{[#(ns.last())）]}
  }
  {
    v(12pt)
    mid(cn([目　录],size:15pt,font:zh-sans,weight:"bold"))
    v(11pt)
    {
      show outline.entry:it=>context{
        set text(top-edge:12pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,justify:false,leading:22pt - 12pt,spacing:22pt - 12pt)
        let hd=it.element
        let loc=hd.location()
        let printed=query(<nchu-heading-position>).find(m=>m.value.source==loc)
        let dest=if printed==none{loc}else{printed.location()}
        let prefix=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(loc))+h(5pt)}
        toc-entry(dest,cn([#prefix#hd.body],size:if hd.level==1{15pt}else{12pt}),inset:if hd.level==1{0pt}else{12pt})
      }
      outline(title:none,depth:3)
    }
    br()
  }
  mark(bm)
  let hdnum(it)=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(7pt)}
  set heading(numbering:china)
  show heading:it=>{
    if it.level==1{
      if it.numbering!=none{
        context { if counter(heading).at(it.location()).first() > 1 {br()} }
        v(23.8pt)
      }
      block(width:100%,sticky:true,above:0pt,below:12pt,mid(h1([
        #context [#metadata((source:it.location(),idx:counter(heading).at(it.location()).first()))<nchu-heading-position>]
        #hdnum(it)#it.body
      ])))
    }else{
      block(width:100%,sticky:true,above:body-leading,below:0pt,clear(cn([#hdnum(it)#it.body],size:if it.level==2{14pt}else{12pt},weight:"bold")))
    }
  }
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:"1",supplement:[表])
  show figure.where(kind:image):set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:center+horizon,stroke:(x,y)=>(top:if y==0{1.1pt},bottom:if y==0{.6pt}))
  show table:t=>block(breakable:true,stroke:(bottom:1.1pt),t)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:11.5pt,entry-spacing:11.5pt))}
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if has(s("appendix")){part([附录],{set heading(numbering:none,outlined:false); s("appendix")})}
}
