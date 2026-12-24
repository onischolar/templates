#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let degree=g("degree")
  let phd=degree in ("academic-doctor","professional-doctor")
  let pro=degree in ("professional-master","professional-doctor")
  let level=if phd{"博士"}else{"硕士"}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(x:27mm,top:35mm,bottom:25mm))
  let sized(c,size:12pt,font:zh-serif,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let title(c,size:16pt,font:zh-sans)=align(center,sized(c,size:size,font:font,weight:"bold"))
  let page-down()=pagebreak(weak:true)
  let plain(c)=page(..paper,header:none,footer:none,numbering:none,{
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
    c
  })
  let table-labels(rows,label-width,font)=grid(columns:(label-width,1fr),row-gutter:8pt,column-gutter:5pt,align:left+horizon,
    ..rows.map(((k,d))=>(sized(k,size:15pt,font:font),align(center,sized(d,size:15pt,font:font)))).flatten())
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let zh-name=authors.join("、")
  set document(title:meta.title,author:authors)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt)
  let fr-header=align(center,block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    sized([北京理工大学#level#[]学位论文],size:10.5pt)
    v(3pt)
    line(length:100%,stroke:.5pt)
  }))
  let footer(fmt)=context align(center,sized(counter(page).display(fmt),size:9pt,font:latin-serif))
  if not blind {
    plain({
      v(1fr)
      title(meta.title,size:18pt)
      v(1fr)
      align(center,block(width:80mm,table-labels((
        ([姓名：],zh-name),([学号：],g("student_id")),([学院：],g("college"))),25mm,zh-sans)))
      if g("cover_date")!=""{v(18pt);title(g("cover_date"),size:15pt)}
      v(48pt)
    })
    if g("spine")==true {
      plain(align(center+horizon,stack(dir:ttb,spacing:0pt,
        ..(if pro{"专业型"}else{"学术型"}).clusters().map(c=>sized(c,size:16pt,font:zh-sans)),
        v(14pt),..str(meta.title).clusters().map(c=>sized(c,size:16pt,font:zh-sans)),
        v(14pt),..zh-name.clusters().map(c=>sized(c,size:16pt,font:zh-sans)),
        v(14pt),..("北京理工大学").clusters().map(c=>sized(c,size:16pt,font:zh-sans)))))
    }
    plain({
      grid(columns:(1fr,1fr),column-gutter:12pt,
        block({sized([中图分类号：#g("classification")],size:10.5pt);parbreak();sized([UDC 分类号：#g("udc")],size:10.5pt);parbreak();sized([学校代码：10007],size:10.5pt)}),
        align(right,sized([学生类型：#g("student_type")],size:11pt,font:zh-sans)))
      v(1fr);title(meta.title,size:18pt);v(0.7fr)
      align(center,block(width:125mm,table-labels((
        ([作 者 姓 名],zh-name),([二级培养单位],g("college")),([指 导 教 师],g("supervisor")),
        ..if pro{(([行业合作导师],g("industry_supervisor")),)}else{()},
        ([答辩委员会主席],g("chair")),
        (if pro{[申 请 类 别]}else{[申 请 学 位]},g("degree_category")),
        (if pro{[学 位 领 域]}else{[一 级 学 科]},g("major")),
        ([学位授予单位],[北京理工大学]),([论文提交日期],g("cover_date"))),45mm,zh-sans)))
      v(35pt)
    })
    if g("title_en")!=""{plain({
      v(1fr);title(g("title_en"),size:18pt,font:latin-serif);v(0.7fr)
      table-labels((
        ([Candidate Name:],if g("author_en")!=""{g("author_en")}else{zh-name}),
        ([School or Department:],g("college_en")),([Faculty Advisor:],g("supervisor_en")),
        ..if pro{(([Industry Collaboration Mentor:],g("industry_supervisor_en")),)}else{()},
        ([Chair of the Defense Committee:],g("chair_en")),([Degree:],g("degree_category_en")),
        ([Major:],g("major_en")),([Degree by:],[Beijing Institute of Technology]),
        ([Submission date:],g("cover_date_en"))),77mm,latin-serif)
      v(38pt)
    })}
    if g("declaration_pdf")!="" {oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,2))}
    else{
      plain({
        title([研究成果声明]);v(24pt)
        set text(size:16pt)
        set par(justify:true,first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt)
        [本人郑重声明：所提交的学位论文是我本人在指导教师的指导下独立完成的研究成果。文中所撰写内容符合以下学术规范（请勾选）：]
        parbreak();[□ 论文综述遵循“适当引用”的规范，全部引用的内容不超过 50%。]
        parbreak();[□ 论文中的研究数据及结果不存在篡改、剽窃、抄袭、伪造等学术不端行为，并愿意承担因学术不端行为所带来的一切后果和法律责任。]
        parbreak();[□ 文中依法引用他人的成果，均已做出明确标注或得到许可。]
        parbreak();[□ 论文内容未包含法律意义上已属于他人的任何形式的研究成果，也不包含本人已用于其他学位申请的论文或成果。]
        parbreak();[□ 与本人一同工作的合作者对此研究工作所做的任何贡献均已在学位论文中作了明确的说明并表示了谢意。]
        parbreak();[特此声明。];v(25pt);align(center,[签　名：　　　　　　日　期：])
      })
      plain({
        title([关于学位论文使用权的说明]);v(24pt)
        set text(size:16pt)
        set par(justify:true,first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt)
        [本人完全了解北京理工大学有关保管、使用学位论文的规定，其中包括：]
        parbreak();[1 学校有权保管、并向有关部门送交学位论文的原件与复印件；]
        parbreak();[2 学校可以采用影印、缩印或其它复制手段复制并保存学位论文；]
        parbreak();[3 学校可允许学位论文被查阅或借阅；]
        parbreak();[4 学校可以学术交流为目的，复制赠送和交换学位论文；]
        parbreak();[5 学校可以公布学位论文的全部或部分内容（保密学位论文在解密后遵守此规定）。]
        v(42pt);align(center,[签　　名：　　　　　　日　期：]);v(17pt);align(center,[导师签名：　　　　　　日　期：])
      })
    }
    if has("acknowledgements"){plain({
      title([致谢]);v(13pt);set text(font:zh-fangsong);set par(justify:true,first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt)
      s("acknowledgements")
    })}
  }
  let h-num="1.1"
  set heading(numbering:h-num)
  show heading: h=>context{
    let depth=h.level
    let prefix=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    let size=(16pt,14pt,12pt).at(depth - 1,default:12pt)
    set par(justify:false,first-line-indent:0pt,leading:22pt - size,spacing:22pt - size)
    block(width:100%,sticky:true,above:if depth<=2{14pt}else{6pt},below:if depth==1{14pt}else{6pt},
      align(if h.numbering==none{center}else{left},sized(prefix+h.body,size:size,font:zh-sans,weight:if depth<=3{"bold"}else{"regular"})))
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ischapter(p)=p.func()==heading and p.depth==1
  let main=nodes(s("body"))
  let captionstyle=10.5pt
  show figure.caption: set text(font:zh-serif,size:captionstyle)
  show figure.caption: set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  let abstract(k,t,tag,keys,keylabel,fnt)={
    if has(k){
      set text(font:fnt)
      title(t,size:16pt,font:if k=="abstract-en"{latin-serif}else{zh-sans});v(14pt)
      set par(first-line-indent:0pt,justify:true,leading:10pt,spacing:10pt)
      [#strong(tag)#s(k)]
      if keys.len()>0{v(14pt);[#strong(keylabel)#keys.join(if k=="abstract-en"{"; "}else{"；"})]}
      page-down()
    }
  }
  {
    set page(..paper,header:fr-header,header-ascent:10pt,footer:footer("I"),footer-descent:8pt)
    counter(page).update(1)
    abstract("abstract",meta.title,[摘要：],meta.keywords_list,[关键词：],zh-serif)
    abstract("abstract-en",if g("title_en")==""{meta.title}else{g("title_en")},[Abstract: ],meta.keywords_en_list,[Key Words: ],latin-serif)
    if main.any(ischapter) {
      show outline.entry: set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:1): set text(size:14pt)
      show outline.entry: set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      outline(title:[目次],depth:3,indent:1.75em)
    }
    if g("list_figures_tables")==true{page-down();outline(title:[插图],target:figure.where(kind:image));page-down();outline(title:[表格],target:figure.where(kind:table))}
    if has("symbols"){page-down();heading([缩写和符号清单],numbering:none);s("symbols")}
    if has("glossary"){page-down();heading([术语表],numbering:none);s("glossary")}
  }
  set page(..paper,header:fr-header,header-ascent:10pt,footer:footer("1"),footer-descent:8pt)
  counter(page).update(1)
  let chapter-run(c,appendix:false)={
    let pieces=nodes(c)
    let starts=pieces.enumerate().filter(((_,x))=>ischapter(x)).map(((i,_))=>i)
    if starts.len()==0{
      if appendix{page-down();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);set figure(numbering:n=>numbering("A1",1,n));set math.equation(numbering:n=>[(#numbering("A1",1,n))]);heading(numbering:"A.1")[];c}else{c}
      return
    }
    if not appendix and starts.first()>0{pieces.slice(0,starts.first()).join()}
    for (i,j) in starts.enumerate(){
      page-down()
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      let num(k)=if appendix{numbering("A1",i + 1,k)}else{numbering("1.1",i + 1,k)}
      set figure(numbering:num)
      set math.equation(numbering:k=>[(#num(k))])
      if appendix and i==0 and j>0{
        let pre=pieces.slice(0,j)

        pieces.at(j);pre.join();pieces.slice(j + 1,starts.at(i + 1,default:pieces.len())).join()
      }else{pieces.slice(j,starts.at(i + 1,default:pieces.len())).join()}
    }
  }
  chapter-run(s("body"))
  if has("bibliography"){page-down();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:11.5pt,entry-spacing:11.5pt)}
  if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1): it=>context{
      let n=counter(heading).at(it.location())
      title([附录 #numbering("A",n.first())]);if it.body not in ([],[ ]){v(12pt);title(it.body)}
    }
    chapter-run(s("appendix"),appendix:true)
  }
  if not blind and has("publications"){page-down();heading([攻读学位期间发表论文与研究成果清单],numbering:none);s("publications")}
  if not blind and has("author-bio"){page-down();heading([作者简介],numbering:none);s("author-bio")}
  if not blind and phd and g("defense_pdf")!=""{oni-embed-pdf-pages(g("defense_pdf"),pages:(1,2))}
}
