#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let degree=meta.at("degree_type",default:"academic-master")
  let level=if degree.ends-with("-doctoral"){"博士"}else{"硕士"}
  let pro=degree.starts-with("professional-")
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let auth-en=if blind{""}else if p("author_en")!=""{p("author_en")}else{meta.authors.map(a=>a.at("name_en",default:a.name)).join(", ")}
  let margins=(x:31.7mm,y:25.4mm)
  let title(t,n,font:zh-sans,weight:"bold")=align(center,text(t,size:n,font:font,weight:weight))
  let mark(s)=[#metadata(s)<tj-head>]
  let header=context{
    let hs=query(<tj-head>).filter(m=>m.location().page()<=here().page())
    if hs.len()>0{
      let x=hs.last().value
      align(center,text(x,size:10.5pt,font:if x==[Abstract]{latin-serif}else{zh-serif}))
    }
  }
  let footer(f)=context align(center,text(size:10.5pt,font:zh-serif,counter(page).display(f)))
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  let cover(en:false)=page(paper:"a4",margin:margins,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    v(19pt);align(center,image("assets/wordmark.png",width:100mm, alt: "同济大学校徽及中英文校名"));v(16pt)
    let group=if en{if pro{[Professional Degree]}else{[Academic Degree]}}else if pro{[（专业学位）]}else{[（学术学位）]}
    title(if en{if level=="博士"{[Doctoral Dissertation]}else{[Master’s Thesis]}}else{[#level 学位论文]},22pt,font:if en{latin-serif}else{zh-kai})
    v(10pt);title(group,16pt,font:if en{latin-serif}else{zh-kai});v(28pt)
    title(if en{g("title_en")}else{meta.title},if en{18pt}else{22pt},font:if en{latin-sans}else{zh-sans})
    if not en and g("cover_note")!=""{v(8pt);title(g("cover_note"),16pt,font:zh-serif,weight:"regular")}
    v(1fr)
    let fields=if en{
      (("Name",auth-en),("Student ID",p("student_id")),("School",g("school_en")),("Discipline Category",g("discipline_category_en"))) + (if pro{(("Degree Category",g("major_en")),("Professional Field",g("subdivision_en")))}else{(("Primary Discipline",g("major_en")),("Secondary Discipline",g("subdivision_en")))}) + (("Research Direction",g("research_en")),("Supervisor",p("supervisor_en")),(if pro{"Industry Supervisor"}else{"Co-supervisor"},p("additional_en")),("Joint Institution",g("joint_en")))
    }else{
      (("姓　名",author),("学　号",p("student_id")),("学　院",g("school")),("学科门类",g("discipline_category"))) + (if pro{(("专业学位类别",g("major")),("专业领域",g("subdivision")))}else{(("一级学科",g("major")),("二级学科",g("subdivision")))}) + (("研究方向",g("research")),("指导教师",p("supervisor")),(if pro{"行业导师"}else{"副指导教师"},p("additional")),("联合培养单位",g("joint")))
    }
    let rows=fields.filter(x=>x.last()!="")
    align(center,block(width:124mm,text(font:if en{latin-serif}else{zh-fangsong},size:16pt,
      grid(columns:(if en{48mm}else{43mm},1fr),row-gutter:5pt,
        ..rows.map(((k,x))=>(align(right,[#k：]),x)).flatten()))))
    v(1fr)
    title(if en{g("date_en")}else{g("date_zh")},16pt,font:if en{latin-serif}else{zh-serif},weight:"regular");v(8pt)
  })
  if not blind{cover();if g("title_en")!="" or s("abstract-en")!=[]{cover(en:true)}}
  set page(paper:"a4",margin:margins,header:header,footer:footer("I"),numbering:"I",header-ascent:5.4mm,footer-descent:10.4mm)
  counter(page).update(1)
  show heading: it=>context{
    let d=calc.min(4,it.level)
    let nums=counter(heading).at(it.location())
    let prefix=if it.numbering==none{[]}else{[#numbering(it.numbering,..nums)#h(1em)]}
    let sz=(16pt,15pt,14pt,12pt).at(d - 1)
    let a=(24pt,24pt,12pt,12pt).at(d - 1)
    let b=(18pt,6pt,6pt,6pt).at(d - 1)
    set par(first-line-indent:0pt,justify:false,leading:.15em,spacing:.15em)
    block(width:100%,above:a,below:b,sticky:true,align(if d==1{center}else{left},
        text([#prefix#it.body],font:if it.body==[Abstract]{latin-sans}else{zh-sans},size:sz,weight:if d==1{"bold"}else{"regular"})))
  }
  let section(k,v,outlined:true,new:true)={
    if new{pagebreak(weak:true)}
    mark(k);heading(k,numbering:none,outlined:outlined);v
  }
  let words(en,w)=if w.len()>0{
    v(8pt);block({set par(first-line-indent:0pt);strong(if en{[Key Words: ]}else{[关键词：]});w.join(if en{", "}else{"，"})})
  }
  if s("abstract")!=[]{section([摘要],{s("abstract");words(false,meta.keywords_list)},outlined:false)}
  if s("abstract-en")!=[]{section([Abstract],{set text(font:latin-serif);s("abstract-en");words(true,meta.keywords_en_list)},outlined:false)}
  section([目录],{
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:24pt)
  },outlined:false)
  if s("symbols")!=[]{section([符号说明],{set text(size:10.5pt,top-edge:1em,bottom-edge:0pt);set par(leading:5.5pt,spacing:5.5pt);s("symbols")},outlined:false)}
  pagebreak(weak:true);set page(numbering:"1",footer:footer("1"));counter(page).update(1)
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..ns)=>if ns.pos().len()==1{[第 #ns.pos().first() 章]}else{numbering("1.1",..ns.pos())})
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let chapters(c,appendix:false)={
    let xs=if c.func()==[].func(){c.children}else{(c,)}
    let is-top(x)=x.func()==heading and x.depth==1
    let main=xs.enumerate().filter(((i,x))=>is-top(x)).map(q=>q.first())
    let unit(a,n)={
      let part(i)=if appendix{numbering("A.1",n,i)}else{numbering("1.1",n,i)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:part)
      show figure.where(kind:table):set figure(supplement:[表],numbering:part)
      set math.equation(numbering:i=>[(#part(i))],supplement:[式])
      a.join()
    }
    if main.len()==0{unit(xs,1)}
    else{
      if main.first()>0{unit(xs.slice(0,main.first()),1)}
      for (k,i) in main.enumerate(){
        if k>0{pagebreak(weak:true)}
        let h=xs.at(i)
        let n=k + 1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let prefix=if k==0 and appendix{xs.slice(0,i)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        if appendix{mark([附录 #numbering("A",n) #h.body]);original-heading(h,[附录 #numbering("A",n) #h.body])}
        else{mark([第 #n 章　#h.body]);h}
        unit(prefix+xs.slice(i+1,main.at(k+1,default:xs.len())),n)
      }
    }
  }
  chapters(s("body"))
  if s("bibliography")!=none and s("bibliography")!=[]{section([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:21pt))}
  if s("appendix")!=[]{pagebreak(weak:true);chapters(s("appendix"),appendix:true)}
  if not blind and s("acknowledgements")!=[]{section([致谢],text(font:zh-fangsong,s("acknowledgements")))}
  if not blind and (s("biography")!=[] or s("publications")!=[]){
    section([个人简历、在读期间发表的学术成果],{set text(size:10.5pt,top-edge:1em,bottom-edge:0pt);set par(leading:5.5pt,spacing:5.5pt);s("biography");s("publications")})
  }
  if not blind{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:if meta.at("two_page_statement",default:false){(1,2)}else{(1,)})}
    else{
      section([同济大学学位论文原创性声明],[
        本人郑重声明：所呈交的学位论文《#meta.title》，是本人在导师指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。
        #v(19pt)#align(right,[学位论文作者签名：　　　　　　　　日期：　　年　月　日])
      ],outlined:false)
      section([同济大学学位论文版权使用授权书],[
        本人完全了解同济大学关于收集、保存、使用学位论文的规定，同意如下各项内容：按照学校要求提交学位论文的印刷本和电子版；学校有权保存论文的印刷本和电子版，并采用影印、缩印、扫描、数字化或其它手段保存论文；学校有权提供目录检索以及提供本论文全文或部分的阅览服务；学校有权按有关规定向国家有关部门或机构送交论文的复印件和电子版；允许论文被查阅和借阅。学校有权将本论文的全部或部分内容授权编入有关数据库出版传播。
        #parbreak()本学位论文属于（在以下方框内打“√”）：
        #parbreak()□ 保密，在　　　年解密后适用本授权书。
        #parbreak()□ 不保密。
        #v(19pt)#align(center,[学位论文作者签名：　　　　　　　指导教师签名：　　　　　　　])
        #v(8pt)#align(center,[日期：　　年　月　日　　　　　　日期：　　年　月　日])
      ],outlined:false)
    }
  }
}
