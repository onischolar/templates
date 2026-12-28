#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let m(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let s(k)=slots.at(k,default:[])
  let title=m("title")
  let name=m("author")
  let blind=m("is_blind")==true
  let br()=pagebreak(weak:true)
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let black(x,size:18pt,weight:"bold")=text(size:size,font:zh-sans,weight:weight,x)
  let sign(k)=if m(k)!=""{box(image("/"+m(k).trim("/",at:start)))}
  let date(k)=if m(k)==""{[　　年　　月　　日]}else{[#m(k)]}
  let head()=place(top,dy:48.5pt,block(width:100%)[
    #mid(text(size:10.5pt)[徐州工程学院毕业论文])
    #v(-3.8pt)
    #line(length:100%,stroke:.75pt)
    #v(-5.75pt)
    #line(length:100%,stroke:2.25pt)
  ])
  set document(title:title,author:if blind or name==""{()}else{(name,)})
  set text(size:12pt,font:zh-serif,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set page(paper:"a4",margin:(left:25mm,right:20mm,y:25mm),header:none,footer:none)
  show raw.where(block:true): oni-raw-block
  if not blind{
    page(margin:(left:25mm,right:20mm,top:0pt,bottom:0pt))[
      #set par(leading:0pt,spacing:0pt,justify:false,first-line-indent:0pt)
      #v(77pt)
      #align(right,block(width:167pt)[
        #black([图书分类号：#m("classification")],size:10.5pt)
        #v(12pt)
        #black([密　　级：#m("confidentiality")],size:10.5pt)
      ])
      #v(30pt)
      #mid(image("assets/school-wordmark.png",width:229.25pt,height:64.2pt))
      #v(20pt)
      #mid(black([毕业论文],size:42pt,weight:"regular"))
      #v(10pt)
      #set par(leading:5pt,spacing:5pt)
      #mid(black(title,size:22pt))
      #if m("title_en")!="" [#v(13pt)#mid(text(font:latin-sans,size:22pt,weight:"bold",upper(m("title_en"))))]
      #v(1fr)
      #set par(leading:4pt,spacing:0pt)
      #let rows=(([学生姓名],name),([学　号],m("student_id")),([班　级],m("class")),([指导教师],m("supervisor")),([专业名称],m("major")),([学院名称],m("school")))
      #for(k,x) in rows{
        pad(left:75pt,grid(columns:(79pt,213pt),column-gutter:10pt,
          block(height:31pt,mid(black(k,size:15pt,weight:"regular"))),
          block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),mid(black([#x],size:15pt,weight:"regular")))))
      }
      #v(36pt)
      #mid(text(size:15pt)[#m("date_year") 年　　#m("date_month") 月　　#m("date_day") 日])
      #v(103pt)
    ]
    page(header:head(),header-ascent:0pt)[
      #set text(size:14pt)
      #set par(leading:16pt,spacing:16pt,first-line-indent:(amount:17.5pt,all:true))
      #v(20pt)
      #mid(black([徐州工程学院毕业论文原创性声明]))
      #v(33.2pt)
      本人郑重声明：所呈交的毕业论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用或参考的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标注。

      本人完全意识到本声明的法律结果由本人承担。

      #v(15pt)
      #plain(grid(columns:(1fr,1fr),[论文作者签名：#sign("originality_signature")],[日期：#date("originality_date")]))
      #v(74pt)
      #mid(black([徐州工程学院毕业论文版权协议书]))
      #v(39pt)
      本人完全了解徐州工程学院关于收集、保存、使用毕业论文的规定，即：本校学生在学习期间所完成的毕业论文的知识产权归徐州工程学院所拥有。徐州工程学院有权保留并向国家有关部门或机构送交毕业论文的纸本复印件和电子文档拷贝，允许论文被查阅和借阅。徐州工程学院可以公布毕业论文的全部或部分内容，可以将本毕业论文的全部或部分内容提交至各类数据库进行发布和检索，可以采用影印、缩印或扫描等复制手段保存和汇编本毕业论文。

      #v(9pt)
      #plain(grid(columns:(1fr,1fr),
        [论文作者签名：#sign("copyright_student")#linebreak()日期：#date("copyright_student_date")],
        [导师签名：#sign("copyright_supervisor")#linebreak()日期：#date("copyright_supervisor_date")]))
    ]
  }
  let foot(style,start) = context{
    let a=query(start)
    if a.len()>0{mid(text(size:9pt,font:latin-serif,numbering(style,here().page()-a.first().location().page()+1)))}
  }
  set page(header:head(),header-ascent:0pt,footer-descent:19pt,footer:foot("I",<xzit-front>))
  [#metadata(none)<xzit-front>]
  let tag(k,x)={
    let words=m(k)
    if ";" in words or "；" in words{words}else{words.split(", ").join(x)}
  }
  let abstract(k,key,label,headmark,eng:false)={
    if s(k) not in ([],none){
      set text(font:if eng{latin-serif}else{zh-serif})
      v(14pt)
      heading(numbering:none,outlined:true,depth:1,label)
      v(11pt)
      s(k)
      if m(key)!=""{v(13pt);plain([#text(weight:"bold",headmark)#if eng {lower(tag(key,"; "))}else{tag(key,"；")}])}
      br()
    }
  }
  show heading.where(level:1):set text(size:18pt,font:zh-sans,weight:"bold")
  show heading.where(level:1):it=>mid(it)
  {
    show heading:it=>it
    abstract("abstract","keywords",[摘要],[关键词：])
  }
  {
    show heading:set text(font:latin-serif,weight:"bold",size:18pt)
    abstract("abstract-en","keywords_en",[Abstract],[Key words: ],eng:true)
  }
  context if m("toc")!=false and query(heading.where(outlined:true)).len()>0{
    mid(black([目　　　录]))
    v(20pt)
    show outline.entry: e=>context{
      let item=e.element
      let loc=item.location()
      let front=query(<xzit-front>).first().location().page()
      let body=query(<xzit-body>).first().location().page()
      let n=if item.numbering==none{[]}else{numbering(item.numbering,..counter(heading).at(loc))+h(.6em)}
      let folio=if loc.page() < body{numbering("I",loc.page()-front+1)}else{str(loc.page()-body+1)}
      block(width:100%,plain(link(loc,[
        #h((item.depth - 1)*1em)#text(font:if item.depth==1 and loc.page()>=body{zh-sans}else{zh-serif},size:12pt,[#n#item.body])
        #box(width:1fr,repeat([·],gap:1.2pt))#folio
      ])))
    }
    outline(title:none,depth:3)
    br()
  }
  set page(footer:foot("1",<xzit-body>))
  [#metadata(none)<xzit-body>]
  counter(heading).update(0)
  set heading(numbering:(..ns)=>ns.pos().map(str).join("."))
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show heading.where(level:1):set block(above:10pt,below:10pt)
  show heading.where(level:1):set text(font:zh-sans,size:18pt,weight:"bold")
  show heading.where(level:1):it=>{v(9.5pt,weak:false);mid(it)}
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:2):set block(above:8.5pt,below:8.5pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):set block(above:8pt,below:8pt)
  show heading.where(level:4):set block(above:7pt,below:7pt)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:7pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(stroke:(x,y)=>(top:if y==0{1pt},bottom:if y==0{.5pt}),align:center+horizon)
  let cont=(x,y)=>none
  show figure.where(kind:table): f=>{
    let start=("xzit-table-start",f.location())
    show figure.caption:c=>{metadata(start);c}
    show table:it=>if it.stroke==cont{it}else{context{
      let hdr=it.children.find(x=>x.func()==table.header)
      if hdr==none{block(breakable:true,stroke:(bottom:1pt),it)}
      else{
        let marker=context{
          let anchor=query(metadata.where(value:start)).first(default:none)
          if anchor!=none and here().page()>anchor.location().page(){
            let n=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
            align(right,plain([续表 #n]));v(5pt)
          }
        }
        let h=table.header(table.cell(colspan:it.columns.len(),inset:(bottom:2pt),marker),table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.5pt),repeat:true)
        table(columns:it.columns,align:it.align,inset:it.inset,stroke:cont,..it.children.map(x=>if x==hdr{h}else{x}),table.hline(stroke:1pt))
      }
    }}
    f
  }
  set math.equation(number-align:right+horizon)
  let body=s("body")
  let flow(xs)=if xs.len()>0{context{
    let ch=counter(heading).get().first()
    let n(x)=str(ch)+"-"+str(x)
    show figure.where(kind:image):set figure(numbering:n,supplement:[图])
    show figure.where(kind:table):set figure(numbering:n,supplement:[表])
    set math.equation(numbering:x=>[(#n(x))],supplement:[式])
    xs.join()
  }}
  let iter=()
  let started=false
  for x in if body.func()==[].func(){body.children}else{(body,)}{
    if x.func()==heading and x.at("depth",default:1)==1{
      if started or iter.len()>0{flow(iter);br()}
      started=true
      iter=()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if x.body in ([结论],[结语]){labeled(heading(numbering:none,x.body),target:x.at("label",default:none))}
      else{x}
    }else{iter.push(x)}
  }
  flow(iter)
  let tails(title,x)={br();heading(numbering:none,title);x}
  if s("bibliography") not in ([],none){tails([参考文献],plain(render-bib(s("bibliography"),size:10.5pt,entry-spacing:9.5pt)))}
  if not blind and s("acknowledgements") not in ([],none){tails([致谢],s("acknowledgements"))}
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
  if s("appendix") not in ([],none){pagebreak(weak:true);render-appendix(s("appendix"))}
}
