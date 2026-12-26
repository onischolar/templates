#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
  let s(k)=slots.at(k,default:none)
  let p(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(v=>v!=none and v!="")}
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let work=if m("work_type")=="design"{"毕业设计"}else{"毕业论文"}
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(top:38.5mm,bottom:38.5mm,left:32mm,right:32mm),numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let titleblock(t,fs:15pt,face:zh-sans)=block(width:100%,above:20pt,below:16pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:20pt-fs,spacing:20pt-fs)
    align(center,text(t,font:face,size:fs,weight:"bold"))
  })
  if not meta.is_blind{
    set page(paper:"a4",margin:(top:20mm,bottom:25mm,left:40mm,right:40mm),numbering:none)
    if m("confidentiality")!=""{align(right,text([密级：#m("confidentiality")],size:14pt))}
    v(35mm)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt,linebreaks:"optimized")
      let raw=m("title")
      let chars=raw.clusters()
      let title=if raw.match(regex("^[一-龥]+$"))!=none and chars.len()>14 and chars.len()<=28{
        let halfway=calc.ceil(chars.len()/2)
        [#chars.slice(0,halfway).join()#linebreak()#chars.slice(halfway).join()]
      }else{raw}
      align(center,text(title,font:zh-sans,size:26pt,weight:"bold"))
      if m("title_en")!=""{v(12pt);align(center,text(m("title_en"),font:latin-serif,size:22pt,weight:"bold"))}
    })
    v(1fr)
    block(width:100%,{
      set text(font:zh-fangsong,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      let fields=(("学　　院",m("department")),("专业班级",m("class_name")),("学　　号",m("student_id")),("学生姓名",names.map(str).join("、")),("指导教师",m("supervisor")),("技术职称",m("supervisor_title")))
      grid(columns:(36mm,1fr),align:(right+top,left+top),row-gutter:9pt,..fields.map(((k,v))=>([#k：],v)).flatten())
      if m("date")!=""{v(12pt);align(center,m("date"))}
    })
    v(30mm)
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:(top:38.5mm,bottom:38.5mm,left:32mm,right:32mm),numbering:"I",number-align:center+bottom)
  counter(page).update(1)
  if p("abstract"){
    {show heading:h=>titleblock([摘　要]);heading([摘　要],numbering:none)}
    s("abstract")
    if meta.keywords_list.len()>0{v(20pt);[关键词：#meta.keywords_list.join("；")]}
    pagebreak(weak:true)
  }
  if p("abstract-en"){
    {show heading:h=>titleblock([ABSTRACT],face:latin-serif);heading([ABSTRACT],numbering:none)}
    {set text(font:latin-serif);s("abstract-en");if meta.at("keywords_en_list",default:()).len()>0{v(20pt);[Key words: #meta.keywords_en_list.join("; ")]}}
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(c=>c.func()==heading){
    counter(page).update(1)
    titleblock([目　录]);{set par(first-line-indent:0pt,justify:false);outline(title:none,depth:3,indent:1em)}
    pagebreak(weak:true)
  }
  if p("symbols"){titleblock([符号说明]);s("symbols");pagebreak(weak:true)}
  set page(numbering:"1",header:{set text(size:10.5pt);set par(first-line-indent:0pt,justify:false);align(center,[沈阳工业大学本科生#work])})
  counter(page).update(1)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[第#a.first()章]}else{numbering("1.1.1",..a)}})
  show heading:h=>{
    if h.level==1 and h.numbering!=none{pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let fs=if h.level==1{15pt}else if h.level==2{14pt}else{12pt}
    set text(font:zh-sans,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:20pt-fs,spacing:20pt-fs)
    block(width:100%,above:if h.level==1{21pt}else if h.level==2{14pt}else{10pt},below:if h.level==1{16pt}else if h.level==2{9pt}else{6pt},sticky:true,
      if h.level==1{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-serif,size:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:zh-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slots.body
  if p("bibliography") or p("bib_manual"){
    pagebreak(weak:true);{show heading:h=>block(width:100%,below:33pt,align(center,text(h,font:zh-sans,size:15pt,weight:"bold")));heading([参考文献],numbering:none)}
    {set text(size:10.5pt);set par(first-line-indent:0pt,leading:6.5pt,spacing:9.5pt)
    if slots.bib_entries.len()>0{if p("bib_manual"){s("bib_manual")};oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6.5pt,entry-spacing:9.5pt)}else if p("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:6.5pt,entry-spacing:9.5pt)}else{s("bib_manual")}}
  }
  if p("acknowledgements") and not meta.is_blind{pagebreak(weak:true);heading([致谢],numbering:none);s("acknowledgements")}
  if p("appendix"){
    pagebreak(weak:true);counter(heading).update(0);set heading(numbering:"附录 A.1")
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())-#n)])
    if not nodes(s("appendix")).any(c=>c.func()==heading and c.depth==1){heading([])}
    s("appendix")
  }
}
