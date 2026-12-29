#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let hspace = h
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k, default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let phd=p("doctoral",default:false)
  let pro=p("professional",default:false)
  let deg=if phd {"博士"}else{"硕士"}
  let lang-en=meta.lang_code=="en"
  let cdeg=if pro{"专业学位"}else{"学术学位"}
  let edeg=(if pro{"PROFESSIONAL"}else{"ACADEMIC"})+" "+(if phd{"DOCTORAL"}else{"MASTER"})+" DISSERTATION"
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let en-names=if named{meta.authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")}else{()}
  let fund=if named{p("funding")}else{""}
  let geo=(x:1.25in,y:2.54cm)
  let en-title=p("title_en",default:if lang-en{meta.title}else{""})
  let ztitle=if lang-en{p("title_zh",default:meta.title)}else{meta.title}
  set document(title:meta.title,author:names)
  set text(font:latin-serif+zh-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:9.6pt,spacing:9.6pt,first-line-indent:(amount:2em,all:true))
  let row(k,v,en:false)=grid(columns:(if en{54mm}else{32mm},1fr),[ #k ],block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),v))
  let cover(en:false)=page(paper:"a4",margin:geo,header:if fund==""{none}else{align(center,text(size:10.5pt,fund))},footer:none)[
    #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    #align(right,grid(columns:(auto,31mm),column-gutter:5pt,
      if en{[University Code:]}else{[学校代码：]},[10255],
      if en{[Student ID:]}else{[学　　号：]},if named{p("student_id")}else{""},
      if en{[CLC Index:]}else{[中图分类法：]},p("clc")))
    #v(25pt)
    #align(center)[
      #if en {image("seal.png",alt:"东华大学校徽",width:28mm)} else {image("wordmark.png",alt:"东华大学校名",width:62mm)}
      #v(17pt)
      #if en{text(font:latin-serif,size:18pt,edeg)}else{text(font:zh-serif,size:22pt,cdeg+deg+"学位论文")}
      #v(24pt)
      #text(font:if en{latin-serif}else{zh-sans},size:22pt,weight:"bold",if en{upper(en-title)}else{ztitle})
    ]
    #v(42pt)
    #set text(size:14pt)
    #if en{
      row("Author:",en-names.join(", "),en:true);v(7pt)
      row("Supervisor:",if named{p("supervisor_en")}else{""},en:true);v(7pt)
      if pro{row("Extramural Supervisor:",if named{p("external_supervisor_en")}else{""},en:true);v(7pt)}
      row(if pro{"Professional Degree Type:"}else{"First-level Discipline:"},p("discipline_en"),en:true);v(7pt)
      row("Research Field:",p("research_field_en"),en:true);v(7pt)
      row("College:",if named{p("school_en")}else{""},en:true);v(7pt)
      row("Date of Submission:",if named{p("deposit_date_en")}else{""},en:true)
    }else{
      row("学位申请人",names.join("、"));v(7pt)
      row("指导教师",if named {p("supervisor")}else{""});v(7pt)
      if pro{row("校外导师",if named{p("external_supervisor")}else{""});v(7pt)}
      row(if pro{"专业学位类别"}else{"一级学科"},p("discipline"));v(7pt)
      row("研究方向",p("research_field"));v(7pt)
      row("所在学院",if named{p("school")}else{""});v(7pt)
      row("提交日期",if named{p("deposit_date")}else{""})
    }
  ]
  cover()
  cover(en:true)
  if named {
    if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"))}
    else{
      page(paper:"a4",margin:geo,header:none,footer:none)[
        #align(center,text(font:zh-sans,size:16pt)[东华大学\ 学位论文原创性声明])
        #v(14pt)
        本人郑重声明：我恪守学术道德，崇尚严谨学风。所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已明确注明和引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品及成果的内容。论文为本人亲自撰写，我对所写的内容负责，并完全意识到本声明的法律结果由本人承担。
        #align(right)[学位论文作者签名：　　　　　\ 日期：　　年　　月　　日]
        #v(16pt)
        #line(length:100%,stroke:.5pt)
        #v(16pt)
        #align(center,text(font:zh-sans,size:16pt)[东华大学\ 学位论文版权使用授权书])
        #v(14pt)
        学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅或借阅。本人授权东华大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。
        #align(center)[本学位论文属于　暂不公开 □，在　年后适用本版权书。\ 可公开 □。]
        #align(right)[导师签名：　　　　学位论文作者签名：　　　　　\ 日期：　　年　　月　　日]
      ]
    }
    page(paper:"a4",margin:geo,header:none,footer:none)[
      #set par(first-line-indent:0pt,justify:false)
      #align(center,text(font:zh-sans,size:16pt,deg+"学位论文答辩委员会名单"))
      #v(22pt)
      #let members=p("committee").split("\n").filter(x=>x!="").map(x=>{
        let a=x.split("|")
        range(4).map(i=>a.at(i,default:""))
      })
      #if members.len()==0{
        members=(("","","","主席"),("","","","委员"),("","","","秘书"))+range(4).map(i=>("","","",""))
      }
      #table(columns:(1fr,1fr,2fr,1fr),inset:(x:4pt,y:8pt),stroke:.6pt,align:center,
        table.header([姓名],[职称],[单位],[备注]),..members.flatten())
      #v(36pt)
      答 辩 人：#names.join("、") \
      答辩地点：#p("defense_place") \
      答辩日期：#p("defense_date")
    ]
  }
  let f(pattern)=context align(center,text(font:latin-serif,size:9pt,numbering(pattern,counter(page).get().first())))
  set page(paper:"a4",margin:geo,header:none,footer:f("I"))
  counter(page).update(1)
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set block(above:12pt,below:20pt)
  show heading.where(level:2):set block(above:20pt,below:11pt)
  let h(t,entry:true)=heading(numbering:none,outlined:entry,t)
  let abstract(en:false)={
    let key=if en{"abstract-en"}else{"abstract"}
    if key in slots{
      if en{
        set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
        set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:1em,all:true))
        if en-title!=""{align(center,text(size:16pt,upper(en-title)))}
        v(32pt)
        show heading:set text(font:latin-serif,size:16pt,weight:"bold")
        h([ABSTRACT])
        slots.at(key)
        if en-names.len()>0 or (named and p("supervisor_en")!=""){
          align(right)[
            #if en-names.len()>0{en-names.join(", ");if p("discipline_en")!=""{[ (#p("discipline_en"))]};linebreak()}
            #if p("supervisor_en")!=""{[Supervised by #p("supervisor_en")]}
          ]
        }
        if meta.keywords_en_list.len()>0{parbreak();v(20pt);text(size:12pt,[*KEY WORDS* #lower(meta.keywords_en_list.join(", "))])}
      }else{
        if ztitle!=""{align(center,text(font:zh-sans,size:16pt,weight:"bold",ztitle))}
        v(10pt)
        h([摘　要])
        set par(leading:6pt,spacing:6pt)
        if fund!=""{footnote([本研究得到#fund 资助。],numbering:"*")}
        slots.at(key)
        if meta.keywords_list.len()>0{parbreak();v(12pt);text(size:14pt,[#text(font:zh-sans)[关键词：]#meta.keywords_list.join(";")])}
      }
      pagebreak(weak:true)
    }
  }
  if lang-en{abstract(en:true);abstract()}else{abstract();abstract(en:true)}
  show outline:set par(first-line-indent:0pt)
  show outline.entry:set text(size:12pt)
  show outline.entry:set block(above:4pt,below:4pt)
  context{
    h(if lang-en {[Contents]}else{[目　录]},entry:false)
    v(12pt)
    let m=query(<main-start>).first().location().page()
    for x in query(heading).filter(q=>q.outlined and q.level<=3){
      let l=x.location()
      let n=counter(page).at(l).first()
      let marks=counter(heading).at(l)
      let idx=if x.numbering==none{[]}else if x.level==1 and x.numbering!="A.1"{[#marks.first().#hspace(.5em)]}else{[#numbering(x.numbering,..marks)#hspace(.5em)]}
      block(width:100%,below:6pt,link(l,[#idx#x.body #box(width:1fr,repeat[.]) #numbering(if l.page() < m{"I"}else{"1"},n)]))
    }
  }
  if p("show_lists",default:false){
    pagebreak(weak:true);outline(title:if lang-en{[List of Figures]}else{[图录]},target:figure.where(kind:image))
    pagebreak(weak:true);outline(title:if lang-en{[List of Tables]}else{[表录]},target:figure.where(kind:table))
  }
  let part(key,t) = if key in slots{pagebreak(weak:true);if key in ("introduction","conclusion"){let intro-content=slots.at(key)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{h(t);intro-content}}else{h(t);slots.at(key)}}
  part("symbols",if lang-en{[List of Symbols]}else{[符号说明]})
  pagebreak(weak:true)
  set page(footer:f("1"))
  counter(page).update(1)
  [#metadata(none)<main-start>]
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{if lang-en{[Chapter #a.first()]}else{[第 #a.first() 章]}}else{numbering("1.1",..a)}
  })
  show figure.where(kind:image):set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table):set figure(numbering:"1",supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show table:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt)
  set table(inset:(x:.4em,y:3pt))
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:9pt)
  part("introduction",if lang-en{[Introduction]}else{[绪论]})
  pagebreak(weak:true)
  if slots.body.func()==[].func() {
    let prior=false
    for x in slots.body.children{
      if x.func()==heading and x.at("depth",default:1)==1{
        if prior{pagebreak(weak:true)}
        prior=true
      }
      x
    }
  }else{slots.body}
  part("conclusion",if lang-en{[Conclusion]}else{[结论]})
  if slots.bib_entries.len()>0 {
    pagebreak(weak:true)
    h(if lang-en{[References]}else{[参考文献]})
    set par(first-line-indent:0pt)
    render-bib(slots.at("bib_manual", default: none),size:12pt,leading:6pt,entry-spacing:9.6pt)
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:9.6pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }else if slots.at("bibliography",default:none) not in (none,[],[ ]){pagebreak(weak:true);h(if lang-en{[References]}else{[参考文献]});render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:9.6pt)}
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"A.1")
    part("appendix",if lang-en{[Appendix]}else{[附录]})
  }
  if named {
    part("biography",[个人简历])
    part("publications",[在学期间获得的学术成果])
    part("acknowledgements",[后记（致谢）])
  }
  part("practice",[翻译作品或艺术实践成果])
  if named and p("spine",default:false){
    page(paper:"a4",margin:geo,header:none,footer:none)[
      #align(center+horizon,rotate(90deg,reflow:true,grid(columns:(96mm,39mm,53mm),column-gutter:5mm,align:center+horizon,
        text(size:12pt,ztitle),text(size:12pt,names.join("、")),text(size:12pt)[东华大学#deg 学位论文])))
    ]
  }
}
