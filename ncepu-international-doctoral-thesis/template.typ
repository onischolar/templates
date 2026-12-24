
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:27mm,x:30mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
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
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let chapter(..xs)=if xs.pos().len()==1{[Chapter #xs.pos().first()]}else if xs.pos().len()==5{numbering("（1）",xs.pos().last())}else{numbering("1.1",..xs.pos())}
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
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let doctoral=true
  let degree="博士"
  let prof=false
  let cn-author=if p("author_cn")!=""{p("author_cn")}else{names.join("、")}
  let degree-word=if prof{"专业"}else{"学术"}
  let school="华北电力大学"
  let head=school+degree+"学位论文"
  let thesis=degree-word+degree+"学位论文"
  let en-thesis=(if doctoral{"Dissertation"}else{"Thesis"})+" for the "+(if prof{"Professional"}else{"Academic"})+(if doctoral{" Doctoral Degree"}else{" Master's Degree"})
  let back()=leaf(box(width:0pt,height:0pt))
  let form(rows,english:false)={
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    grid(columns:(if english{62mm}else{44mm},1fr),column-gutter:5pt,row-gutter:8pt,align:left+top,
      ..rows.map(((k,b))=>(text(k,size:14pt,font:if english{latin-serif}else{zh-sans}),text([#b],size:14pt))).flatten())
  }
  let en-title()={
    if meta.title!=""{cen(meta.title,n:if meta.title.len()>76{18pt}else{22pt},f:latin-serif,w:"bold")}
  }
  leaf({
    v(1fr);cen(thesis,n:24pt,w:"bold")
    v(1.1fr);cen(g("title_cn"),n:22pt,f:zh-sans,w:"bold");v(13pt);en-title()
    v(1.1fr);cen(cn-author,n:18pt,w:"bold")
    v(.6fr);cen(g("date"),n:18pt,w:"bold");v(.7fr)
  });back()
  leaf({
    grid(columns:(1fr,1fr),row-gutter:5pt,[国内图书分类号：#g("class_code")],[学校代码：10054],
      [国际图书分类号：#g("udc")],[密　级：#g("confidentiality")])
    v(1fr);cen(thesis,n:18pt,w:"bold");v(13pt);cen(g("title_cn"),n:22pt,f:zh-sans,w:"bold")
    v(1.2fr)
    form(((degree+"研究生：",cn-author),("导　　师：",p("advisor")),("申请学位：",g("degree_applied")),
      ..(if doctoral and not prof and g("subject")!=""{(("学　　科：",g("subject")),)}else{()}),
      (if prof{"专业领域："}else if doctoral{"专　　业："}else{"学科专业："},g("major")),
      ..(if doctoral and prof{(("学习方式：",g("study_mode")),)}else{()}),("所在学院：",p("department")),
      ("答辩日期：",p("defense")),("授予学位单位：",school)))
    v(.6fr)
  });back()
  leaf({
    [Classified Index: #g("class_code")#linebreak()U.D.C: #g("udc")]
    v(1fr);cen(en-thesis,n:18pt,f:latin-serif);v(13pt);en-title();v(1.2fr)
    form((("Candidate:",names.join(", ")),("Supervisor:",p("advisor_en")),("Co-Supervisor:",p("coadvisor_en")),
      (if prof{"Professional Degree Applied for:"}else{"Academic Degree Applied for:"},g("degree_en")),
      ..(if doctoral and not prof and g("subject_en")!=""{(("Subject:",g("subject_en")),)}else{()}),
      ("Speciality:",g("major_en")),..(if doctoral and prof{(("Cultivation ways:",g("study_mode_en")),)}else{()}),
      ("School:",p("department_en")),("Date of Defence:",p("defense_en")),
      ("Degree-Conferring-Institution:","North China Electric Power University")),english:true)
    v(.6fr)
  });back()
  let rule={
    stack(dir:ttb,spacing:1pt,block(width:100%,cen(head,n:9pt)),
      line(length:100%,stroke:.8mm),line(length:100%,stroke:.45pt))
  }
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else{
    page(..sheet,header:rule,header-ascent:10mm,footer:none,numbering:none,{
      cen([华北电力大学学位论文原创性声明],n:18pt,f:zh-sans,w:"bold");v(13pt)
      if not anonymous and "declaration" in slots{slots.declaration}
      else{
        [本人郑重声明：此处所提交的学位论文《#g("title_cn")》，是本人在导师指导下，在华北电力大学攻读学位期间独立进行研究工作所取得的成果。论文中除已注明部分外不包含他人已发表或完成的研究成果。对本文的研究工作做出重要贡献的个人和集体，均已在文中以明确方式注明。论文由本人撰写，未使用人工智能代写。本声明的法律结果将完全由本人承担。]
      }
      v(13pt);[作者签名：　　　　　　日期：　　年　月　日]
      v(26pt);cen([华北电力大学学位论文使用授权书],n:18pt,f:zh-sans,w:"bold");v(13pt)
    [学位论文系研究生在华北电力大学攻读学位期间在导师指导下完成的成果，知识产权归属华北电力大学所有，学位论文的研究内容不得以其它单位的名义发表。研究生完全了解华北电力大学关于保存、使用学位论文的规定，同意学校保留并向有关部门送交论文的复印件和电子版本，同意学校将学位论文的全部或部分内容编入有关数据库进行检索，允许论文被查阅和借阅，学校可以为存在馆际合作关系的兄弟高校用户提供文献传递服务和交换服务。本人授权华北电力大学，可以采用影印、缩印或其他复制手段保存论文，可以公布论文的全部或部分内容。]
      parbreak()
      [保密论文在保密期内遵守有关保密规定，解密后适用于此使用权限规定。]
      parbreak();[本人知悉学位论文的使用权限，并将遵守有关规定。]
      v(10pt);[本学位论文属于（请在相应方框内打“√”）]
      parbreak();[□公开　□内部　□秘密　□机密　□绝密]
      v(14pt);[作者签名：　　　　　　日期：　　年　月　日]
      v(12pt);[导师签名：　　　　　　日期：　　年　月　日]
    })
  }
  back()
  let folio(loc)={
    let start=query(<ncepu-body>).at(0,default:none)
    numbering(if start!=none and loc.page()>=start.location().page(){"1"}else{"I"},..counter(page).at(loc))
  }
  let blank(p)=query(<ncepu-before-body>).zip(query(<ncepu-after-body>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let header=context if not blank(here().page()){
    let h=query(heading.where(level:1)).filter(j=>j.location().page()<=here().page()).at(-1,default:none)
    let top=if doctoral and calc.odd(here().page()) and h!=none{
      if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    }else{"Doctoral Dissertation of North China Electric Power University"}
    stack(dir:ttb,spacing:1pt,block(width:100%,cen(top,n:9pt)),
      line(length:100%,stroke:.8mm),line(length:100%,stroke:.45pt))
  }
  set page(..sheet,header:header,header-ascent:10mm,footer-descent:5mm,footer:context if not blank(here().page()){cen(folio(here()),n:9pt)},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(18pt,15pt,14pt,12pt).at(n - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if n==1{center}else{left},block(above:(17pt,8.5pt,8.5pt,0pt).at(n - 1,default:0pt),below:if n<=3{8.5pt}else{0pt},sticky:true,it))
  }
  let kw(t,k,sep,eng:false)=if k.len()>0{
    v(17pt);block({set par(first-line-indent:0pt);text(t,font:latin-serif.slice(0, -2) + zh-sans,weight:"bold");if eng{lower(k.join(sep))}else{k.join(sep)}})
  }
  let body=nodes(slots.body)
  counter(page).update(1)
  if "abstract" in slots and "abstract-en" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,", ",eng:true)})
  }else if "abstract" in slots{
    title([Abstract],{slots.abstract;kw([Keywords: ],meta.keywords_list,", ",eng:true)})
  }
  let contents(english)={
    let values=g("toc_cn").split("|")
    let words=("References":"参考文献","Acknowledgements":"致谢","Index":"索引","Symbols and Abbreviations":"物理量名称及符号表",
      "Papers Published and Other Achievements During Doctoral Study":"攻读博士学位期间发表的学术论文及其它成果",
      "Research Work During Doctoral Study":"攻读博士学位期间参加的科研工作","Author Biography":"作者简介")
    show outline.entry: it=>context{
      let y=it.element
      let hs=query(heading).filter(x=>x.numbering!=none and x.outlined and x.level<=3)
      let i=hs.position(x=>x.location()==y.location())
      let app=query(<ncepu-app>).find(a=>a.location().page()==y.location().page() and y.level==1)
      let label=if english and y.body==[摘　要]{[Abstract (In Chinese)]}else if english and y.body==[Abstract]{[Abstract (In English)]}
        else if english{it.body()}else if app!=none{[附录#app.value #g("appendices_cn").split("|").at(app.value - 1,default:"")]}
        else if i!=none and values.at(i,default:"")!=""{values.at(i)}else{words.at(if y.body.func()==text{y.body.text}else{""},default:it.body())}
      let prefix=if not english and y.level==1 and y.numbering!=none{[第#counter(heading).at(y.location()).first()章]}else{it.prefix()}
      link(y.location(),it.indented(prefix,[
        #text(label,font:if english{latin-serif}else if it.level==1{zh-sans}else{face},size:if english and it.level==1{14pt}else{12pt},weight:if english and it.level==1{"bold"}else{"regular"})
        #h(.3em)#box(width:1fr,it.fill)#h(.3em)#folio(y.location())
      ]))
    }
    outline(title:none,depth:3,indent:1em)
  }
  if body.any(root){
    title([目　录],contents(false),listed:false)
    if doctoral or g("english_toc")==true{title([Contents],contents(true),listed:false)}
    if g("catalogs")==true{
      title([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false)
      title([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  if "symbols" in slots{title([Symbols and Abbreviations],slots.symbols)}
  [#metadata(none)<ncepu-before-body>];pagebreak(weak:true,to:"odd");[#metadata(none)<ncepu-after-body>];counter(page).update(1);[#metadata(none)<ncepu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context {
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    let bits=if f.body.func()==table{(f.body,)}else{nodes(f.body)}
    let it=bits.first()
    let h=if it.func()==table{it.children.at(0,default:none)}else{none}
    if f.caption!=none and h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
      let n=h.children.len()
      let token=("ncepu-table",f.location())
      let repeat=table.cell(colspan:n,inset:0pt,context {
        let anchor=query(metadata).find(x=>x.value==token)
        if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([Table #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) (continued)],n:10.5pt))
        }
      })
      block(width:100%,breakable:true,{
        block(sticky:true,above:0pt,below:f.gap,{metadata(token);f.caption})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
        if bits.len()>1{bits.slice(1).join()}
      })
    }else{f}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[Equation],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let k=items.position(root)
    let items=if appendix{
      if k==none{(heading([]),)+items}
      else if k>0{
        let pre=items.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(items.at(k),)+pre+items.slice(k+1)
      }else{items}
    }else{items}
    for x in items{
      if root(x){
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<ncepu-app>]
          let h=heading([Appendix #n　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    let end-dot(c)=if c.func()==text{text(c.text.replace(regex("[.。]$"),""))}else if c.func()==[].func() and c.children.len()>0{
      let kids=c.children;kids.slice(0,kids.len() - 1).join()+end-dot(kids.last())
    }else{c}
    title([References],{slots.at("bib_manual", default: none);oni-bib-default(entries:slots.bib_entries.map(e=>(..e,body:end-dot(e.body))),leading:5pt,entry-spacing:0pt)})
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(xs,appendix:true)
  }
  if "publications" in slots or "achievements-blind" in slots{
    title([Papers Published and Other Achievements During Doctoral Study],if anonymous{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if doctoral and ("participation" in slots or "participation-blind" in slots){
    title([Research Work During Doctoral Study],if anonymous{slots.at("participation-blind",default:[])}else{slots.at("participation",default:[])})
  }
  if not anonymous and "acknowledgements" in slots{title([Acknowledgements],slots.acknowledgements)}
  if doctoral and not anonymous and "biography" in slots{title([Author Biography],slots.biography)}
  if "thesis-index" in slots{title([Index],slots.at("thesis-index"))}
  if g("spine")==true{
    leaf({
      align(center,block(width:12mm,height:227mm,{
        align(center,stack(dir:ttb,spacing:2pt,..meta.title.clusters().map(x=>text(x,font:zh-sans,size:12pt))))
        v(1fr)
        align(center,stack(dir:ttb,spacing:2pt,..head.clusters().map(x=>text(x,font:zh-sans,size:12pt))))
      }))
    },m:(top:40mm,bottom:30mm,x:30mm))
  }
}
