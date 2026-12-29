#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let priv(k)=if blind {""}else{g(k)}
  let n=if blind {()} else {meta.authors.map(a=>a.name)}
  let eng=if blind {()} else {meta.authors.map(a=>a.at("name_en",default:"")).filter(v=>v not in ("",none))}
  let pro=g("degree_type")=="professional"
  let serif=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let black=zh-sans
  let paper=(paper:"a4",margin:(left:30mm,right:25mm,top:27mm,bottom:30mm),header:none,footer:none)
  let pt(n,c,f:serif,w:"regular")=text(size:n,font:f,weight:w,top-edge:n,bottom-edge:0pt,c)
  let center-row(n,c,f:serif,w:"regular")=align(center,block(width:100%,above:0pt,below:0pt,pt(n,c,f:f,w:w)))
  set text(font:serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.6pt,spacing:8.6pt,justify:true)
  set document(title:meta.title,author:n)
  set page(..paper)
  let next()=pagebreak(weak:true)
  let line(v,w)=box(width:w,stroke:(bottom:.55pt),align(center,v))
  let tick(k,label)=box([#box(width:8pt,height:8pt,stroke:.55pt,align(center+horizon,if g("permission")==k{pt(7pt,[√],f:black)}else{[]})) #label])
  page(paper:"a4",margin:(x:0pt,y:0pt),header:none,footer:none,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let x=if pro {79.45pt}else{85.1pt}
    place(top+left,dx:x,dy:72.1pt,image("seal.jpg",alt:"上海海事大学校徽",width:79.5pt))
    place(top+left,dx:if pro {333pt}else{339pt},dy:88.2pt,stack(spacing:6pt,
      pt(14pt,[学校代码：10254],f:zh-kai),
      pt(14pt,[　学　号：#priv("student_id")],f:zh-kai),
      pt(14pt,[　密　级：#g("security")],f:zh-kai),
    ))
    place(top+center,dy:225pt,image("wordmark.jpg",alt:"上海海事大学校名",width:304.45pt))
    place(top+center,dy:287pt,center-row(22pt,[SHANGHAI MARITIME UNIVERSITY],f:latin-serif))
    place(top+center,dy:326pt,center-row(26pt,text(tracking:3pt,[硕士学位论文]),f:black,w:"bold"))
    place(top+center,dy:360pt,center-row(18pt,[MASTER’S THESIS],f:latin-serif))
    let label=if pro {[专业名称：]} else{[学科专业：]}
    let advisor=if pro {[指导教师：]}else{[指导老师：]}
    let vals=(if pro {[专业学位]}else{[学术学位]},meta.title,g("program"),n.join("、"),priv("advisor"),g("completed_date"))
    let form=block(width:376pt,{
      let keys=([学位类别：],[论文题目：],label,[作者姓名：],advisor,[完成日期:])
      grid(columns:(108pt,268pt),row-gutter:13pt,align:(left+top,center+top),
        ..keys.zip(vals).map(((k,v))=>(pt(22pt,k,f:zh-kai,w:"bold"),block(width:100%,stroke:(bottom:.52pt),inset:(bottom:3pt),pt(if v==meta.title {20pt}else{22pt},v,f:zh-kai,w:"bold")))).flatten()
      )
    })
    context {
      let dy=calc.min(if pro {512pt}else{547pt},766pt-measure(form,width:376pt).height)
      place(top+left,dx:if pro {106pt}else{112pt},dy:dy,form)
    }
  })
  if not blind {
    page(paper:"a4",margin:(x:31.7mm,top:27mm,bottom:30mm),header:none,footer:none,{
      set par(first-line-indent:(amount:2em,all:true),leading:17pt,spacing:17pt,justify:true)
      set text(font:sans,size:14pt,top-edge:14pt,bottom-edge:0pt)
      v(35pt);center-row(16pt,[论文独创性声明],f:black)
      v(40pt)
      [本论文是我个人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人或者其他机构已经发表或撰写过的研究成果。其他同志对本研究的启发和所做的贡献均已在论文中作了明确的声明并表示了感谢。]
      align(right,[作者签名：#line([],60pt)　日期：#line([],64pt)])
      v(106pt);center-row(16pt,[学位论文版权使用授权书],f:black)
      v(40pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权上海海事大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      parbreak()
      [本学位论文属于（请在以下相应方框内打“√”）：]
      parbreak()
      [#tick("confidential",[保密])，在 #if g("permission")=="confidential" and g("release_year")!="" {g("release_year")}else{line([],23pt)} 年解密后适用本使用授权书。]
      parbreak()
      [#tick("non-confidential",[不保密。])]
      align(right,[作者签名：#line([],57pt)　导师签名：#line([],56pt)　日期：#line([],56pt)])
    })
  }
  set page(..paper)
  let kw(k)={let q=meta.at(k,default:());if q==none{()}else{q}}
  let front=s("abstract")!=[] or s("abstract-en")!=[]
  if s("abstract")!=[] {
    center-row(16pt,[摘　要],f:black,w:"bold");v(15pt)
    s("abstract")
    if kw("keywords_list").len()>0 {v(15pt);block({set par(first-line-indent:0pt);[#pt(12pt,[关键词],f:black,w:"bold")：#kw("keywords_list").join("，")]})}
    next()
  }
  if s("abstract-en")!=[] {
    set text(font:latin-sans,lang:"en",size:12pt)
    center-row(16pt,g("title_en"),f:latin-sans,w:"bold")
    v(20pt);center-row(12pt,[ABSTRACT],f:latin-sans,w:"bold");v(26pt)
    s("abstract-en")
    if not blind and (eng.len()>0 or g("advisor_en")!="") {
       block(width:100%,align(right,{
         if eng.len()>0 {[#eng.join(", ") #if g("program_en")!="" {[(#g("program_en"))]}]}
         if g("advisor_en")!="" {linebreak();[Directed by #g("advisor_en")]}
       }))
    }
    if kw("keywords_en_list").len()>0 {v(24pt);block([*KEYWORDS* #kw("keywords_en_list").join(", ")])}
    next()
  }
  if front and s("body")!=[] {
    center-row(16pt,[目　录],f:black,w:"bold");v(34pt)
    set par(first-line-indent:0pt)
    outline(title:none,depth:3,indent:12pt)
    next()
  }
  set page(..paper,numbering:"1",footer:context center-row(10.5pt,counter(page).display("1"),f:latin-serif),footer-descent:12pt)
  counter(page).update(1)
  set math.equation(number-align:right+horizon)
  let chapter=state("shmtu-chapter",1)
  let appendix=state("shmtu-appendix",false)
  let child-num(n)=if appendix.get() {numbering("A.1",chapter.get(),n)}else{numbering("1－1",chapter.get(),n)}
  set math.equation(numbering:n=>[(#child-num(n))])
  show figure.where(kind:image):set figure(supplement:[图],numbering:child-num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:child-num)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10.5pt)
  let nscheme(..nums)={
    let ns=nums.pos()
    let q=ns.last()
    if ns.len()==1 {[#numbering("一",q)、]}
    else if ns.len()==2 {[（#numbering("一",q)）]}
    else if ns.len()==3 {[#q.]}
    else {[（#q）]}
  }
  set heading(numbering:nscheme)
  show heading: h=>context {
    let c=counter(heading).at(h.location())
    let prefix=if h.numbering==none {[]}else{numbering(h.numbering,..c)}
    let title=[#prefix #h.body]
    if h.level==1 {
      next()
      if h.numbering!=none {
        chapter.update(c.first())
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      }
      block(width:100%,below:34pt,sticky:true,center-row(16pt,title,f:black,w:"bold"))
    } else {
      block(width:100%,above:if h.level==2 {18pt}else{9pt},below:6pt,sticky:true,
        align(left,pt(12pt,title,f:black,w:"bold")))
    }
  }
  let section(label,c,owned-heading:false)=if c!=[] {
    let slot-nodes=if owned-heading{if c.has("children"){c.children}else{(c,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{c}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}
if owned-root==none{heading(label,numbering:none)}else{{set heading(numbering:none);slot-nodes.at(owned-root)}};remaining-slot}
  section([引言],s("introduction"),owned-heading:true)
  s("body")
  section([结论],s("conclusion"))
  if not blind {section([致谢],s("acknowledgements"))}
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:8pt,entry-spacing:8pt)
  }
  if s("appendix")!=[] {
    appendix.update(true);chapter.update(1)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    let raw=s("appendix")
    let nodes=if raw.func()==[].func(){raw.children}else{(raw,)}
    if not nodes.any(x=>x.func()==heading and x.depth==1) {heading([附录],numbering:none)}
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1 {[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    s("appendix")
  }
}
