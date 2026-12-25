#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let degree=g("degree")
  let doctor=degree=="doctor"
  let professional=degree=="professional"
  let kind=if doctor{"博士"}else{"硕士"}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.first(default:"")
  let print-edition=g("duplex")==true
  let sheet=(paper:"a4",margin:25mm)
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let next()=pagebreak(weak:true)
  let c(body,size:18pt,font:zh-sans,bold:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let checkbox=box(width:9pt,height:9pt,stroke:.6pt,baseline:1pt)
  let auth()={
    c([武汉大学学位论文使用授权协议书],size:16pt)
    c([（一式两份，一份论文作者保存，一份留学校存档）],size:10.5pt,font:zh-serif,bold:false)
    v(14pt)
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:2em,leading:12pt,spacing:10pt)
    if has("authorization"){s("authorization")}
    else{
      [本学位论文作者愿意遵守武汉大学关于保存、使用学位论文的管理办法及规定，即：学校有权保存学位论文的电子版和印刷本，并提供文献检索与阅览服务；学校可以采用影印、缩印、数字化或其它复制手段保存论文；在以教学与科研服务为目的前提下，学校可以向本校认证用户公布部分及全部内容。]
      parbreak()
      [1、在本论文提交当年，同意向本校认证用户以及中国高等教育文献保障系统（CALIS）之高校学位论文系统提供查询及前十六页浏览服务。]
      parbreak()
      [2、在本论文提交#checkbox 当年／#checkbox 一年／#checkbox 两年／#checkbox 三年以后，允许本校认证用户在线浏览全文，学校可以为存在馆际合作关系的图书馆提供全文文献传递服务。]
    }
    v(15pt)
    set par(first-line-indent:0pt,justify:false)
    [论文作者（签名）：#box(width:36mm,stroke:(bottom:.5pt),height:12pt)]
    parbreak()
    [学　号：#g("student_id")]
    parbreak()
    [学　院：#g("department")]
    parbreak()
    [日期：　　　年　　月　　日]
  }
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none and f.caption!=none{
      let n=numbering(f.numbering,..f.counter.at(f.location()))
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:4pt)
        text([#f.supplement #n（续）#h(.6em)#f.caption.body],font:zh-serif,size:10.5pt)
        v(5pt)
      }))
    }else{[（续）]}
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set document(title:meta.title,author:names)
  if doctor{
    leaf({
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    set text(font:zh-fangsong,size:14pt)
    grid(columns:(1fr,1fr),row-gutter:6pt,align:(left+top,right+top),
      [分类号 #g("clc")],[密级 #g("classification")],
      [U D C #g("udc")],[编号 10486])
    v(if doctor{20mm}else{15mm})
    c([武 汉 大 学],size:22pt,font:zh-serif,bold:false)
    v(5mm)
    c(if professional{[硕士专业学位论文]}else if doctor{[博士学位论文]}else{[硕　士　学　位　论　文]},size:22pt,font:zh-serif,bold:not doctor)
    v(if doctor{25mm}else{15mm})
    c(meta.title,size:26pt,font:zh-kai,bold:false)
    if not meta.is_blind{
      v(1fr)
      set text(font:zh-serif,size:14pt)
      let rows=(
        ([研究生姓名：],name),
        ([学　　号：],g("student_id")),
        ([指导教师姓名、职称：],g("supervisor")),
        (if professional{[专业类别（领域）：]}else if doctor{[学科专业名称：]}else{[专业名称：]},g("major"))
      )+if not professional{(([研究方向：],g("direction")),)}else{()}
      align(center,block(width:132mm,grid(columns:(52mm,1fr),row-gutter:10pt,column-gutter:2mm,align:(right+top,left+top),..rows.map(((a,b))=>(a,b)).flatten())))
      v(if doctor{25mm}else{20mm})
      c(g("date"),size:16pt,font:zh-sans)
    }
    v(8mm)
  })
  }else{
    leaf({
      set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
      set text(font:zh-fangsong,size:14pt)
      v(7pt)
      let filled(v)=box(width:28mm,stroke:(bottom:(thickness:.4pt,dash:"dotted")),inset:(bottom:1pt),align(left,v))
      grid(columns:(1fr,1fr),row-gutter:12.5pt,align:(left+top,right+top),
        [分类号 #filled(g("clc"))],[密　级 #filled(g("classification"))],
        [U D C #filled(g("udc"))],[编　号 #filled("10486")])
      v(24mm)
      align(center,image("assets/wordmark.png",width:54.1mm,alt:"武汉大学"))
      v(3mm)
      c(if professional{[硕 士 专 业 学 位 论 文]}else{[硕 士 学 位 论 文]},size:22pt,font:zh-sans,bold:true)
      v(32mm)
      context{
        let title=c(meta.title,size:26pt,font:zh-kai,bold:false)
        title
        v(calc.max(0pt,126pt - measure(title,width:160mm).height))
      }
      if not meta.is_blind and (name!="" or g("major")!="" or g("supervisor")!=""){
        set text(font:zh-serif,size:14pt)
        let data=(
          ([研 究 生 姓 名：],name),
          ([学　　　　 号：],g("student_id")),
          ([指导教师姓名、职称：],g("supervisor")),
          (if professional{[专业类别（领域）：]}else{[专 业 名 称：]},g("major"))
        )+if not professional{(([研 究 方 向：],g("direction")),)}else{()}
        align(center,block(width:114mm,grid(columns:(52mm,1fr),row-gutter:17.5pt,column-gutter:2mm,align:(right+top,left+top),..data.map(((a,b))=>(a,b)).flatten())))
        v(1fr)
        c(g("date"),size:16pt,font:zh-sans,bold:false)
      }
      v(11mm)
    })
  }
  if g("title_en")!="" or g("author_en")!=""{
    leaf({
      v(25mm)
      c(g("title_en"),size:22pt,font:latin-serif,bold:false)
      v(22mm)
      if not meta.is_blind{c(if g("author_en")!=""{g("author_en")}else{name},size:14pt,font:latin-serif,bold:false)}
    })
  }
  if not meta.is_blind and (name!="" or has("declaration")){
    leaf({
      if not doctor{v(56pt)}
      c([论文原创性声明],size:18pt,bold:doctor)
      v(if doctor{24pt}else{60pt})
      set text(font:zh-serif,size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:if doctor{10pt}else{17.2pt},spacing:if doctor{10pt}else{17.2pt})
      pad(x:if doctor{0pt}else{7mm},{
        if has("declaration"){s("declaration")}
        else if doctor{[本人的学位论文是在导师指导下独立撰写并完成的，学位论文没有剽窃、抄袭、造假等违反学术道德、学术规范和侵权行为，否则，本人愿意承担由此而产生的法律责任和法律后果，特此郑重声明。]}
        else{[本人郑重声明：所呈交的学位论文，是本人在导师指导下，独立进行研究工作所取得的研究成果。除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]}
        v(30pt)
        set par(first-line-indent:0pt,justify:false)
        align(right,[学位论文作者（签名）：　　　　　　　　　#linebreak()　　　年　　月　　日])
      })
    })
    if doctor and print-edition{leaf(auth())}
  }
  if doctor and has("innovations"){
    leaf({
      c([博士生自认为的论文创新点],size:18pt)
      v(16pt)
      s("innovations")
    })
  }
  let running=context{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
    let starts=query(<whu-section-start>).filter(e=>e.location().page()<=here().page())
    let latest=starts.last(default:none)
    let n=if latest==none{counter(page).get().first()}else{here().page()-latest.location().page()+1}
    align(center,text(if calc.odd(n){meta.title}else{"武汉大学"+kind+"学位论文"},font:zh-serif,size:10.5pt))
  }
  let folio=fmt=>context align(center,text(counter(page).display(fmt),font:latin-serif,size:10.5pt))
  let body=slots.body
  let children=body.at("children",default:(body,)).filter(x=>x!=none)
  let has-headings=children.any(x=>x.func()==heading)
  let any-front=has("abstract") or has("abstract-en")
  if any-front or has-headings{
    set page(..sheet,header:running,header-ascent:9mm,footer:folio("I"),footer-descent:9mm,numbering:"I")
    counter(page).update(1)
    [#metadata(none)<whu-section-start>]
    show heading.where(numbering:none):set text(font:zh-sans,size:18pt,weight:"bold")
    show heading.where(numbering:none):it=>block(width:100%,above:0pt,below:14pt,sticky:true,align(center,it))
    if has("abstract"){
      heading([中文摘要],numbering:none,outlined:true)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(12pt)
        set par(first-line-indent:0pt)
        text([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-sans)
      }
      next()
    }
    if has("abstract-en"){
      show heading.where(numbering:none):set text(font:latin-serif,size:18pt,weight:"bold")
      heading([Abstract],numbering:none,outlined:true)
      set text(font:latin-serif,lang:"en",size:12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);set par(first-line-indent:0pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
      next()
    }
    if has-headings{
      c([目　录],size:18pt)
      v(14pt)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      next()
    }
  }
  if print-edition and has-headings{
    set page(..sheet,header:none,footer:none,numbering:none)
    pagebreak(to:"odd",weak:true)
  }
  set page(..sheet,header:running,header-ascent:9mm,footer:folio("1"),footer-descent:9mm,numbering:"1")
  counter(page).update(1)
  if has-headings{[#metadata(none)<whu-section-start>]}
  set heading(numbering:"1.1")
  show heading.where(level:1):it=>{
    if it.numbering!=none{next()}
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:0pt,below:12pt,align(center,text(it,font:zh-sans,size:if it.body==[参考文献]{14pt}else{16pt},weight:"bold")))
  }
  show heading.where(level:2):it=>block(width:100%,above:20pt,below:8pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    text(it,font:zh-sans,size:14pt,weight:"bold")
  })
  show heading.where(level:3):it=>block(width:100%,above:8pt,below:8pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    text(it,font:zh-sans,size:12pt,weight:"bold")
  })
  let num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num, gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show figure.caption:set align(center)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:n=>[(#num(n))],number-align:right)
  for x in children{
    if x.func()==heading and x.at("depth",default:1)==1{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    x
  }
  let end(t)={
    next()
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end([参考文献])
    let standard=g("style") in ("",none,"https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/GB-T-7714%E2%80%942005%EF%BC%88%E8%91%97%E8%80%85-%E5%87%BA%E7%89%88%E5%B9%B4%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89/GB-T-7714%E2%80%942005%EF%BC%88%E8%91%97%E8%80%85-%E5%87%BA%E7%89%88%E5%B9%B4%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89.csl")
    if standard{
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt)
      s("bib_manual")
      let priority=("zh","ja","en","ru")
      let entries=slots.bib_entries.sorted(key:e=>(if e.lang in priority{priority.position(x=>x==e.lang)}else{4},e.at("order",default:e.index)))
      oni-bib-default(mode:"hanging",entries:entries,hanging-indent:2em,leading:9.5pt,entry-spacing:9.5pt)
    }else{
      render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
    }
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    for x in s("appendix").at("children",default:(s("appendix"),)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      x
    }
  }
  if doctor and has("publications") and not meta.is_blind{
    end([攻博期间发表的与学位论文相关的科研成果目录])
    s("publications")
  }
  if has("acknowledgements") and not meta.is_blind{
    end([致谢])
    s("acknowledgements")
  }
  if not meta.is_blind and (name!="" or has("authorization")) and (not doctor or not print-edition){
    leaf(auth())
  }
}
