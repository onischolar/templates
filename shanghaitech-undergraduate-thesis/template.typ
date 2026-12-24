#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,x:31.7mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif;let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else if xs.pos().len()==5{numbering("（1）",xs.pos().last())}else{numbering("1.1",..xs.pos())}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let ug=true
  let doc=not ug and g("doctoral")==true
  let degree=if doc{"博士"}else{"硕士"};let body=nodes(slots.body)
  let school="上海科技大学";let en-school="ShanghaiTech University"
  let logo(w)=image("wordmark.png",width:w)
  let cover-field(b,eng,under,wrap)=if not under{cen(b,n:14pt,f:face,w:"bold")}else if not wrap{block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(b,n:14pt,f:face))}else{layout(area=>{
    let src=if b==none{""}else{b};let words=if eng{src.split(" ")}else{src.clusters()};let sep=if eng{" "}else{""};let line="";let out=()
    for part in words{let next=if line==""{part}else{line+sep+part};if line!="" and measure(text(next,font:face,size:14pt)).width>area.width{out.push(line);line=part}else{line=next}}
    for part in out+(line,){block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(part,n:14pt,f:face))}
  })}
  let form(rows,eng:false,under:true)={
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(if eng{46mm}else{38mm},1fr),row-gutter:13pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,font:face,size:14pt),cover-field(b,eng,under,k=="Subject:" or k=="题　　目："))).flatten())
  }
  if not anonymous and g("cover_cn_pdf")!=""{oni-embed-pdf-pages(g("cover_cn_pdf"),pages:(1,))}
  else{
    leaf({
      if ug{v(16mm);align(left,logo(53.9mm))}
      else{
        if g("confidentiality")!=""{align(right,[密级：#g("confidentiality")　#g("class_years")])}
        v(10mm);align(center,logo(104.8mm))
      }
      v(if ug{55pt}else{24pt})
      cen(if ug{"本科毕业论文（设计）"}else{degree+"学位论文"},n:22pt,f:zh-sans,w:"bold")
      v(1.5fr)
      if not ug{cen(meta.title,n:15pt,f:zh-sans,w:"bold");v(1fr)}
      form(if ug{
        (("题　　目：",meta.title),("学生姓名：",names.join("、")),("学　　号：",p("student_id")),
          ("入学年份：",p("year")),("所在学院：",p("department")),("攻读专业：",g("major")),("指导教师：",p("advisor")))
      }else{
        (("作者姓名：",names.join("、")),("指导教师：",p("advisor")),("学位类别：",g("degree_name")),
          ("学科专业：",g("major")),("培养单位：",p("department")),("完成日期：",g("date")))
      },under:ug)
      v(1fr)
      if ug{cen(school,n:12pt);v(12pt);cen(g("date"),n:12pt)}
      v(.3fr)
    },m:(top:26mm,bottom:23mm,x:38mm))
  }
  if not anonymous and g("cover_en_pdf")!=""{oni-embed-pdf-pages(g("cover_en_pdf"),pages:(1,))}
  else{
    leaf({
      if ug{v(5mm);align(left,logo(53.9mm))}
      else{v(10mm);align(center,logo(104.8mm))}
      v(if ug{53pt}else{27pt})
      cen(if ug{"THESIS"}else if doc{"DOCTORAL DISSERTATION"}else{"MASTER’S THESIS"},n:22pt,f:latin-serif,w:"bold")
      v(1.2fr)
      if not ug{cen(g("title_en"),n:15pt,f:latin-serif,w:"bold");v(1fr)}
      form(if ug{
        (("Subject:",g("title_en")),("Student Name:",p("author_en")),("Student ID:",p("student_id")),
          ("Year of Entrance:",p("year")),("School:",p("department_en")),("Major:",g("major_en")),
          ("Advisor:",p("advisor_en")))
      }else{
        (("Author:",p("author_en")),("Supervisor:",p("advisor_en")),("Degree:",g("degree_en")),
          ("Discipline:",g("major_en")),("Institution:",p("department_en")),("Date:",g("date_en")))
      },eng:true,under:ug)
      v(1fr)
      if ug{cen(en-school,n:12pt,f:latin-serif);v(12pt);cen([Date: #g("date_en")],n:12pt,f:latin-serif)}
      v(.3fr)
    },m:(top:24mm,bottom:23mm,x:35mm))
  }
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else{
    leaf({
      v(44pt);cen(school,n:18pt,f:zh-sans,w:"bold");v(14pt)
      cen(if ug{[毕业论文(设计)学术诚信声明]}else{[学位论文原创性声明]},n:18pt,f:zh-sans,w:"bold");v(30pt)
      let t=if ug{[毕业论文（设计）]}else{[学位论文]}
      [本人郑重声明：所呈交的#t，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(55pt);align(center,[作者签名：　　　　　　#linebreak()日期：　　　年　月　日])
    })
  }
  if not anonymous and g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
  else{
    leaf({
      v(44pt);cen(school,n:18pt,f:zh-sans,w:"bold");v(14pt)
      cen(if ug{[毕业论文（设计）版权使用授权书]}else{[学位论文授权使用声明]},n:18pt,f:zh-sans,w:"bold");v(30pt)
      let t=if ug{[毕业论文（设计）]}else{[学位论文]}
      [本#t 作者同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权上海科技大学可以将本#t 的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本#t。]
      v(18pt);[本论文属于]
      align(center,[保密 □，在　　年解密后适用本授权书。#linebreak()不保密 □。])
      v(7pt);[（请在以上方框内打“√”）]
      v(28pt);grid(columns:(1fr,1fr),row-gutter:12pt,[作者签名：],[指导教师签名：],[日期：　　年　月　日],[日期：　　年　月　日])
    })
  }
  let start()={
    let a=query(heading.where(level:1)).find(j=>j.numbering!=none)
    if a!=none{a}else{query(<sht-body>).at(0,default:none)}
  }
  let pg(loc)={
    let a=query(<sht-front>).at(0,default:none)
    let b=start()
    let body=b!=none and loc.page()>=b.location().page()
    let first=if body{b}else{a}
    let n=if first==none{1}else{calc.max(1,loc.page() - first.location().page() + 1)}
    (numbering(if body{"1"}else{"I"},n),n,body)
  }
  let head=context {
    if ug{
      block(width:100%,{
        grid(columns:(auto,1fr),column-gutter:12pt,align:left+horizon,
          image("wordmark.png",height:11.7mm),align(right,text(meta.title,size:9pt,font:face)))
        v(2pt);line(length:100%,stroke:.8pt)
      })
    }else{
      let (x,n,main)=pg(here())
      let h=query(heading.where(level:1)).filter(j=>j.location().page()<=here().page()).at(-1,default:none)
      let label=if h==none{[]}else{h.body}
      cen(if calc.odd(n){label}else{meta.title},n:9pt)
      line(length:100%,stroke:.8pt)
    }
  }
  let foot=context {
    let (num,n,main)=pg(here())
    if ug and main{
      let b=start()
      let end=query(<sht-end>).at(0,default:none)
      let total=if b==none or end==none{n}else{end.location().page()-b.location().page()+1}
      cen([第 #num 页　共 #total 页],n:9pt,f:latin-serif+zh-serif)
    }else if ug or not main{cen(num,n:9pt,f:latin-serif)}
    else{align(if calc.odd(n){right}else{left},text(num,size:9pt,font:latin-serif))}
  }
  set page(..sheet,margin:if ug{(top:34mm,bottom:25.4mm,x:31.7mm)}else{margin},header:head,
    header-ascent:if ug{18mm}else{10.4mm},footer:foot,footer-descent:if ug{7.9mm}else{10.4mm},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    let ordinary=it.numbering!=none
    set text(font:if (ug and ordinary and n>=3) or (not ordinary and it.body==[Abstract]){face}else{latin-serif.slice(0, -2) + zh-sans},weight:if ordinary and n>=2{"regular"}else{"bold"},
      size:if ug{(16pt,14pt,12pt).at(n - 1,default:12pt)}else{if n==1{14pt}else{12pt}})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    let gap=if ug{(7pt,18pt,12pt).at(n - 1,default:0pt)}else{(7pt,24pt,12pt).at(n - 1,default:0pt)}
    align(if n==1{center}else{left},block(inset:(left:if (ug and n>1) or n>=4{21pt}else{0pt}),above:gap,below:if n==1{18pt}else if n>=4{.75 * 10.5pt}else{6pt},sticky:true,it))
  }
  let kw(t,k,sep)=if k.len()>0{v(8pt);block({set par(first-line-indent:0pt);strong(t);k.join(sep)})}
  [#metadata(none)<sht-front>]
  if "abstract" in slots{
    if ug{cen(meta.title,n:16pt,f:zh-sans,w:"bold");v(12pt)}
    heading([摘　要],numbering:none,outlined:false);slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();set text(font:latin-serif,lang:"en")
    if ug{cen(g("title_en"),n:16pt,f:latin-serif,w:"bold");v(12pt)}
    heading([Abstract],numbering:none,outlined:false);slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")
  }
  if body.any(root){
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{14pt}else{12pt},font:zh-sans)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context pg(it.element.location()).first()
    ]))
    title([目　录],outline(title:none,depth:3,indent:1em),listed:false)
  }
  if not ug and body.any(root){context if query(figure.where(kind:image)).len()+query(figure.where(kind:table)).len()>0{
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#context pg(it.element.location()).first()
    ]))
    title([图表目录],{
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
    },listed:false)
  }}
  if "symbols" in slots{title([符号说明],slots.symbols)}
  if ug{new()}else{pagebreak(weak:true,to:"odd")}
  [#metadata(none)<sht-body>];counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}else if ug{context cen([#(if it.kind==table{[表]}else{[图]}) #it.counter.display(it.numbering) #cn],n:10.5pt)}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context{
    let token=("sht-table-start",f.location());show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续表）],n:10.5pt);v(4pt)}})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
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
  show math.equation.where(block:true):it=>if ug or it.numbering==none{it}else{layout(area=>{let gap=(area.width - measure(math.equation(it.body,block:false)).width)/2 - 60pt;
    block(width:100%,{if gap>0pt{place(right+horizon,dx:-4.4em,line(length:gap,stroke:(paint:black,thickness:.45pt,dash:"dotted")))};
    it})})}
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0;let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()};let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func();if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<sht-app>]
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A.1",1,k));set math.equation(numbering:k=>[（#numbering("A.1",1,k)）]);q}}
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography not in (none,[]){
    title([参考文献],{render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:6pt,entry-spacing:0pt)
      if ug{oni-bib-default(entries:slots.bib_entries,leading:6pt,entry-spacing:0pt)}
      else{
        let entries=slots.bib_entries;set text(size:10.5pt)
        for lang in ("zh","ja","en","ru","other"){
          let rows=entries.filter(e=>if lang=="other"{not ("zh","ja","en","ru").contains(e.lang)}else{e.lang==lang})
          if rows.len()>0{oni-bib-default(mode:"hanging",entries:rows,hanging-indent:2em,leading:6pt,entry-spacing:0pt)}
        }
      }})
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){series((heading(depth:1,[]),)+xs,appendix:true)}else{series(xs,appendix:true)}
  }
  if ug and not anonymous and "publications" in slots{title([研究成果],slots.publications)}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if not ug and anonymous and "achievements-blind" in slots{title([攻读学位期间发表的学术论文与研究成果],slots.at("achievements-blind"))}
  if not ug and not anonymous and ("publications" in slots or "biography" in slots){
    title([作者简历及攻读学位期间发表的学术论文与研究成果],{
      slots.at("biography",default:[]);slots.at("publications",default:[])
    })
  }
  [#metadata(none)<sht-end>]
  if not ug and not anonymous and g("spine")==true{
    leaf({
      let letters(s)=stack(dir:ttb,spacing:1pt,..s.clusters().map(x=>text(x,font:zh-sans,size:12pt)))
      align(center,block(width:14mm,height:225mm,{align(center,letters(meta.title));v(1fr);align(center,letters(names.at(0,default:"")));v(1fr);align(center,letters(school))}))
    },m:(top:30mm,bottom:30mm,x:31.7mm))
  }
}
