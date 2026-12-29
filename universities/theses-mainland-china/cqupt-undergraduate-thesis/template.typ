#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let cn=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:25mm))
  let plain(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true)
  let fmt(c,n:16pt,f:zh-sans)=align(center,text(c,size:n,font:f,weight:"bold"))
  let intro(t)=block(width:100%,sticky:true,below:6pt,fmt(t))
  let line(v)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),align(center,v))
  let part(k)=k in slots and slots.at(k)!=[]
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind{
    plain({
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      set text(size:14pt,weight:"bold")
      align(right,block(width:56mm,grid(columns:(23mm,1fr),row-gutter:5pt,[编　号：],line(g("document_no")),[审定成绩：],line(g("grade")))))
      v(5mm);align(center,image("logo1.jpg",alt:"重庆邮电大学校名",width:108mm))
      v(2mm);fmt([本科毕业设计（论文）],n:26pt,f:cn)
      v(3mm);align(center,image("logo2.jpg",alt:"重庆邮电大学校徽",width:35mm));v(4mm)
      let rows=(([中文题目],meta.title),([英文题目],g("title_en")),([学院名称],g("school")),([学生姓名],names.join("、")),
        ([专　业],g("major")),([班　级],g("student_class")),([学　号],g("student_id")),([指导教师],g("advisor")),([答辩组负责人],g("defense_lead")))
      align(center,block(width:139mm,grid(columns:(33mm,1fr),row-gutter:3pt,align:left+horizon,
        ..rows.map(((label,v))=>(label,line(v))).flatten())))
      v(9mm);fmt(g("completed"),n:14pt,f:cn);v(2mm);fmt([重庆邮电大学教务处制],n:14pt,f:cn)
    })
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{page(paper:"a4",margin:0pt,header:none,footer:none,image("official-unsigned-form.svg",alt:"学院本科毕业设计（论文）诚信承诺书。本人郑重承诺：我向学院呈交的论文《空白题名》，是本人在指导教师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明并致谢。本人完全意识到本声明的法律结果由本人承担。年级、专业、班级、承诺人签名、日期。\n学位论文版权使用授权书。本人完全了解重庆邮电大学有权保留、使用学位论文纸质版和电子版的规定，即学校有权向国家有关部门或机构送交论文，允许论文被查阅和借阅等。本人授权重庆邮电大学可以公布本学位论文的全部或部分内容，可编入有关数据库或信息系统进行检索、分析或评价，可以采用影印、缩印、扫描或拷贝等复制手段保存、汇编本学位论文。（注：保密的学位论文在解密后适用本授权书。）学生签名、指导老师签名及各自的日期。",width:100%,height:100%))}
  }
  let foot(n)=context align(center,text(counter(page).display(n),font:cn,size:9pt))
  let hr(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(center,text(c,size:10.5pt,font:cn)))
  let official=[重庆邮电大学本科毕业设计（论文）]
  set page(..paper,header:none,footer:foot("I"),numbering:none,footer-descent:10mm)
  counter(page).update(1)
  let summary(c,ks,t,tag,eng:false)={
    if eng{set text(font:latin-serif,lang:"en");intro(t);c}else{intro(t);c}
    if ks.len()>0{v(11pt);par([#strong(tag)#ks.join(if eng{", "}else{"，"})])}
  }
  if part("abstract"){summary(slots.abstract,meta.keywords_list,[摘要],[关键词：]);br()}
  if part("abstract-en"){summary(slots.at("abstract-en"),meta.keywords_en_list,[Abstract],[KEY WORDS: ],eng:true);br()}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let is-ch(c)=c.func()==heading and c.depth==1
  let hs(..nums)={
    let a=nums.pos()
    if a.len()==1{[第 #a.first() 章#h(1em)]}
    else{[#numbering("1.1",..a)#h(.6em)]}
  }
  set heading(numbering:hs)
  show heading:e=>context{
    let sz=(16pt,15pt,14pt,12pt).at(e.level - 1,default:12pt)
    let p=if e.numbering==none{[]}else{numbering(e.numbering,..counter(heading).at(e.location()))}
    block(width:100%,sticky:true,above:if e.level==1{17pt}else{13pt},below:if e.level==1{16.5pt}else{13pt},
      align(if e.level==1{center}else{left},text([#p#e.body],font:zh-sans,size:sz,weight:"bold")))
  }
  let seq=nodes(slots.body)
  if seq.any(is-ch){
    set page(..paper,header:context hr(if calc.odd(counter(page).get().first()){[目录]}else{official}),footer:foot("I"),numbering:none,header-ascent:14mm,footer-descent:10mm)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:if e.level==1{8pt}else{0pt},{
      set text(size:if e.level==1{12pt}else{10.5pt})
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      e.indented(e.prefix(),[#e.body()#h(.4em)#box(width:1fr,e.fill)#h(.4em)#context counter(page).at(e.element.location()).first()])
    }))
    outline(title:[目录],depth:3)
    for (k,t) in (("figures",[插图]),("tables",[表格]),("symbols",[符号及缩略词说明])){
      if part(k){br();intro(t);slots.at(k)}
    }
  }
  let header()=context{
    let p=here().page()
    let chapters=query(<cqupt-running>).filter(x=>x.location().page()<=p)
    let last=chapters.at(-1,default:none)
    if last!=none{
      let first=query(<cqupt-running>).first().location().page()
      hr(if calc.odd(p - first + 1){last.value}else{official})
    }
  }
  set page(..paper,numbering:none,footer:foot("1"),header:header(),header-ascent:14mm,footer-descent:10mm)
  counter(page).update(1)
  set figure.caption(separator:h(.65em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:cn)
  show figure.caption:set align(center)
  show table:set text(size:10.5pt)
  let add-mark(v)=[#metadata(v)<cqupt-running>]
  let chap=0
  for n in seq{
    if is-ch(n){
      if chap>0{br()}
      chap+=1
      add-mark([第 #chap 章 #n.body])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let k=calc.max(1,chap)
    set figure(numbering:i=>numbering("1.1",k,i))
    set math.equation(numbering:i=>[(#numbering("1.1",k,i))])
    n
  }
  let tail(t,c)={br();add-mark(t);heading(t,numbering:none);c}
  if slots.bibliography not in (none,[]){tail([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt))}
  if not blind and part("acknowledgements"){tail([致谢],slots.acknowledgements)}
  if part("appendix"){
    let aa=nodes(slots.appendix)
    let first=aa.position(is-ch)
    if first==none{
      br();add-mark([附录 A]);heading([附录 A],numbering:none)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      set figure(numbering:i=>numbering("A.1",1,i))
      set math.equation(numbering:i=>[(#numbering("A.1",1,i))])
      slots.appendix
    }else{
      let intro=aa.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      let ai=0
      for n in (aa.at(first),)+intro+aa.slice(first+1){
        if is-ch(n){
          br()
          ai+=1
          let key=[附录 #numbering("A",ai)　#n.body]
          add-mark(key)
          let tag=n.at("label",default:none)
          if tag==none{heading(key,numbering:none)}else{[#heading(key,numbering:none)#tag]}
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }else{
          let j=calc.max(ai,1)
          set figure(numbering:i=>numbering("A.1",j,i))
          set math.equation(numbering:i=>[(#numbering("A.1",j,i))])
          n
        }
      }
    }
  }
}
