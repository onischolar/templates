#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let en=m("language")=="en"
  let degree=if m("document_kind")=="design"{[本科毕业设计]}else{[本科毕业论文]}
  let style=m("heading_style")
  let title=m("title")
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let face=if en{latin-serif}else{zh-serif}
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:25mm,right:20mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let chunks=seq(slots.body)
  let main=chunks.any(x=>x.func()==heading)
  let work=slots.body not in (none,[],[ ])
  let schoolheader=block(width:100%,{
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
    align(center,[温州大学#degree])
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let centertext(c,size:18pt,f:zh-strong,w:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(center,text(font:f,size:size,weight:w,c))
  })
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:if en{6pt}else{2pt},spacing:if en{6pt}else{2pt})
  page(..sheet,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    v(35pt)
    align(center,image("assets/wordmark.png",width:232pt,alt:"温州大学校名"))
    v(20pt)
    align(center,image("assets/logo.png",width:65pt,alt:"温州大学校徽"))
    v(18pt)
    centertext(degree,size:26pt,f:zh-serif,w:"regular")
    if m("graduation_year")!=""{centertext([（#m("graduation_year")届）],size:14pt,f:zh-serif)}
    v(18pt)
    let underline(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),align(center,c))
    set text(font:zh-serif,size:16pt)
    grid(columns:(32mm,1fr),column-gutter:6pt,row-gutter:13pt,align:left+bottom,
      [题　目：],underline(title),
      [学　院：],underline(m("college")),
      [专　业：],underline(m("major")),
      [班　级：],underline(private("class_id")),
      [姓　名：],underline(name),
      [学　号：],underline(private("student_id")),
      [指导老师：],underline(private("supervisor")),
      [完成日期：],underline(m("date")))
  })
  if not meta.is_blind and (name!="" or has("declaration")){
    page(..sheet,header:none,footer:none,numbering:none,{
      centertext([#m("college")本科毕业设计（论文）],size:16pt)
      v(10pt)
      centertext([诚信承诺书],size:18pt)
      v(20pt)
      if has("declaration"){s("declaration")}else{
        set par(first-line-indent:0pt,leading:6pt,spacing:10pt)
        [1、本人郑重地承诺所呈交的毕业设计（论文），是在指导教师 #private("supervisor") 老师的指导下严格按照学校和学院有关规定完成的。]
        [2、本人在毕业论文（设计）中引用他人的观点和参考资料均加以注释和说明。]
        [3、本人承诺在毕业论文（设计）选题和研究过程中没有抄袭他人研究成果和伪造相关数据等行为。]
        [4、在毕业论文（设计）中对侵犯任何方面知识产权的行为，由本人承担相应的法律责任。]
        v(30pt)
        align(center,[毕业论文（设计）作者签名：#h(35mm)])
        v(20pt)
        align(center,[班级：#private("class_id")　学号：#private("student_id")])
        v(20pt)
        align(center,[　　年　　月　　日])
      }
    })
  }
  if has("abstract") or has("abstract-en") or main{
    pagebreak(weak:true)
    set page(..sheet,numbering:"I",number-align:center+bottom,header:schoolheader)
    counter(page).update(1)
    if has("abstract"){
      [#metadata(none)<wzu-cn-abstract>]
      centertext(title,size:18pt)
      if name!="" or private("supervisor")!=""{centertext([作者：#name　指导教师：#private("supervisor")],size:10.5pt,f:zh-serif,w:"regular")}
      if m("college")!=""{centertext([温州大学#m("college")　浙江温州　#m("postal_code")],size:10.5pt,f:zh-serif,w:"regular")}
      v(12pt)
      {set text(font:zh-serif,size:10.5pt);set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt);text(font:zh-strong,weight:"bold")[摘要：];s("abstract")}
      if meta.keywords_list.len()>0{v(10pt);set par(first-line-indent:0pt);text(font:zh-strong,size:10.5pt,weight:"bold")[关键词：];text(size:10.5pt,meta.keywords_list.join("，"))}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      [#metadata(none)<wzu-en-abstract>]
      if m("title_en")!=""{centertext(m("title_en"),size:18pt,f:latin-serif)}
      if private("name_en")!="" or private("supervisor_en")!=""{centertext([Author: #private("name_en")　Advisor: #private("supervisor_en")],size:10.5pt,f:latin-serif)}
      if m("college_en")!=""{centertext([#m("college_en"), Wenzhou University, Wenzhou, Zhejiang #m("postal_code")],size:9pt,f:latin-serif)}
      v(12pt)
      {set text(font:latin-serif,size:12pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt);strong([Abstract: ]);s("abstract-en");if meta.keywords_en_list.len()>0{v(12pt);strong([Key words: ]);meta.keywords_en_list.join(", ")}}
      pagebreak(weak:true)
    }
    if main{
      centertext(if en{[Contents]}else{[目　录]},size:18pt,f:if en{latin-serif}else{zh-strong})
      v(12pt)
      show outline.entry:set text(font:face,size:12pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      let frontrow(t,label)=context {
        let loc=query(label).first().location()
        block(width:100%,above:0pt,below:4pt,{
          set text(font:face,size:12pt,weight:"bold")
          set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
          link(loc,t)
          box(width:1fr,repeat(gap:2pt)[.])
          link(loc,numbering("I",counter(page).at(loc).first()))
        })
      }
      if has("abstract"){frontrow([摘要],<wzu-cn-abstract>)}
      if has("abstract-en"){frontrow([Abstract],<wzu-en-abstract>)}
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
  }
  if work or has("acknowledgements") or has("bibliography") or has("appendix") or has("foreign-translation"){
    set page(..sheet,numbering:"1",number-align:center+bottom,header:schoolheader)
    counter(page).update(1)
    let headingnum=(..ns)=>{
      let n=ns.pos();let i=n.last();let l=n.len()
      if en or style=="decimal"{numbering("1.1",..n)}
      else if style=="chapter"{if l==1{[第#numbering("一",i)章]}else if l==2{[第#numbering("一",i)节]}else if l==3{[#numbering("一",i)、]}else{numbering("1.1",..n)}}
      else{if l==1{[#numbering("一",i)、]}else if l==2{[（#numbering("一",i)）]}else if l==3{[#i.]}else{numbering("1.1",..n)}}
    }
    set heading(numbering:headingnum)
    show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show heading:set block(width:100%,above:8pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:15pt)
    show heading.where(level:3):set text(size:14pt)
    let chapnum=n=>[#counter(heading).get().first()-#n]
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[图]},numbering:chapnum,gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:chapnum,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set math.equation(numbering:n=>[(#chapnum(n))],number-align:right)
    show math.equation:set block(above:6pt,below:6pt)
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let headtext(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(headtext).join("")}else if c.has("body"){headtext(c.body)}else{""}
    let first=true
    let intro=false
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        let t=headtext(x.body)
        intro=t in ("前言","序言","Preface")
        reset()
        if intro or t in ("结论","结束语","Conclusion","Conclusions"){show heading.where(level:1):set heading(numbering:none);x}else{x}
      }else if intro and x.func()==heading{show heading:set heading(numbering:none);x}else{x}
    }
    let endtitle(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
    if not meta.is_blind and has("acknowledgements"){endtitle(if en{[Acknowledgements]}else{[致谢]});s("acknowledgements")}
    if has("bibliography"){endtitle(if en{[References]}else{[参考文献]});render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:3pt)}
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#if en{[Appendix]}else{[附录]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let appnum=n=>[#numbering("A",calc.max(1,counter(heading).get().first()))-#n]
      show figure.where(kind:image):set figure(numbering:appnum)
      show figure.where(kind:table):set figure(numbering:appnum)
      set math.equation(numbering:n=>[(#appnum(n))])
      reset()
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(if en{[Appendix]}else{[附录]},numbering:none);s("appendix")}else{
        let initial=true
        for x in ap{
          if x.func()==heading and x.at("depth",default:1)==1{if not initial{pagebreak(weak:true)};reset();initial=false}
          x
        }
      }
    }
    if has("foreign-translation"){endtitle(if en{[Foreign Literature Translation]}else{[外文文献译文]});s("foreign-translation")}
  }
}
