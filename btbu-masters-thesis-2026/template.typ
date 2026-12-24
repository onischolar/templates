#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let priv(k)=if blind{""}else{g(k)}
  let kw(k)={let a=meta.at(k,default:());if a==none{()}else{a}}
  let n=if blind{()}else{meta.authors.map(a=>a.name)}
  let en=if blind{()}else{meta.authors.map(a=>a.at("name_en",default:"")).filter(x=>x not in ("",none))}
  let equiv=g("degree_type")=="equivalency"
  let pro=g("degree_type")=="professional"
  let degree=if equiv{[同等学力人员硕士学位论文]}else{[硕士学位论文]}
  let dtype=if pro {[（专业学位）]}else{[（学术学位）]}
  let roman=latin-serif
  let song=roman+zh-serif
  let black=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:72pt,bottom:72pt),header:none,footer:none)
  set page(..sheet)
  set document(title:meta.title,author:n)
  set text(size:12pt,lang:"zh",font:song,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let pt(k,c,f:song,w:"regular")=text(size:k,font:f,weight:w,top-edge:k,bottom-edge:0pt,c)
  let ctr(k,c,f:black,w:"regular")=align(center,block(width:100%,above:0pt,below:0pt,pt(k,c,f:f,w:w)))
  let next()=pagebreak(weak:true)
  let rule(v,w)=box(width:w,stroke:(bottom:.54pt),align(center,v))
  let logo=align(center,grid(columns:(45.8pt,188.5pt),column-gutter:.6pt,align:center+horizon,image("seal.jpeg",width:45.8pt),image("wordmark.jpeg",width:188.5pt,height:47pt)))
  let lab(c)=pt(14pt,c,f:black)
  let cval(c)=pt(14pt,c)
  let supervisors=[#priv("advisor") #if priv("advisor_title")!="" {[　职称：#priv("advisor_title")]}]
  let names=if en.len()>0 {[#n.join("、")（#en.join(", ")）]}else{n.join("、")}
  let rows(keys,values)=grid(columns:(92pt,290pt),row-gutter:8.9pt,align:(left+top,center+top),..keys.zip(values).map(((k,c))=>(lab(k),cval(c))).flatten())
  let cover-title(outer:false)={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    block(width:100%,[
      #pt(16pt,[论文题名（中文）：],f:black)#pt(16pt,if outer {underline(meta.title)}else{meta.title})
      #linebreak()
      #pt(16pt,[论文题名（英文）：],f:black)#pt(18pt,if outer {underline(g("title_en"))}else{g("title_en")},f:roman)
    ])
  }
  let cover=(paper:"a4",margin:(left:30mm,right:25mm,y:0pt),header:none,footer:none)
  page(..cover,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    place(top+center,dy:155pt,logo)
    place(top+center,dy:225pt,ctr(36pt,degree,w:"bold"))
    if not equiv {place(top+center,dy:286pt,ctr(28pt,dtype,w:"bold"))}
    place(top+left,dy:385pt,cover-title(outer:true))
    let form=rows(
      ([学 科 专 业：],[研 究 方 向：],[作 者 姓 名：],[作 者 学 号：],[指 导 教 师：],[所 在 学 院：]),
      (g("discipline"),g("direction"),n.join("、"),priv("student_id"),supervisors,g("school")),
    )
    place(top+left,dx:36pt,dy:562pt,form)
    place(top+center,dy:761pt,ctr(12pt,g("date_cn"),f:song))
  })
  page(..cover,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    place(top+left,dy:80pt,grid(columns:(1fr,1fr),row-gutter:9pt,
      lab([中图分类号：#g("clc")]),lab([学校代码：#g("university_code")]),
      lab([UDC 分类号：#g("udc")]),lab([密　　级：#g("security")]),
    ))
    place(top+center,dy:155pt,logo)
    place(top+center,dy:224pt,ctr(36pt,degree,w:"bold"))
    if not equiv {place(top+center,dy:282pt,ctr(28pt,dtype,w:"bold"))}
    place(top+left,dy:350pt,cover-title())
    place(top+left,dx:36pt,dy:509pt,
      rows(([作 者 姓 名：],[作 者 学 号：],[指 导 教 师：],[校 外 导 师：],[申 请 学 位：],[学 科 专 业：],[研 究 方 向：],[培 养 单 位：]),
        (names,priv("student_id"),supervisors,priv("external_advisor"),g("degree_name"),g("discipline"),g("direction"),g("institution"))))
    place(top+center,dy:753pt,ctr(12pt,g("date_cn"),f:song))
  })
  page(..cover,{
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
    place(top+center,dy:98pt,block(width:424pt,ctr(16pt,g("title_en"),f:roman,w:"bold")))
    place(top+center,dy:249pt,block(width:100%,align(center,pt(16pt,[
      Dissertation Submitted to#linebreak()
      Beijing Technology and Business University#linebreak()
      in Partial Fulfillment of the Requirement#linebreak()
      for the Degree of#linebreak()
      #g("degree_name_en")
    ],f:roman))))
    place(top+center,dy:483pt,ctr(16pt,[by],f:roman))
    place(top+center,dy:512pt,ctr(16pt,en.join(", "),f:roman))
    if g("discipline_en")!="" {place(top+center,dy:555pt,ctr(16pt,[(#g("discipline_en"))],f:roman))}
    place(top+center,dy:604pt,ctr(16pt,[Dissertation Supervisor: #priv("advisor_en")],f:roman))
    place(top+center,dy:700pt,ctr(16pt,g("date_en"),f:roman))
  })
  if s("errata")!=[] {
    page(..sheet,{ctr(18pt,[勘误页],w:"bold");v(20pt);[论文题名：#meta.title];parbreak();if not blind{[作者姓名：#n.join("、")];parbreak()};s("errata")})
  }
  if not blind {
    page(..sheet,{
      v(35pt);ctr(18pt,[学位论文原创性声明])
      v(23pt)
      [本人郑重声明：所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注引用和致谢的地方外，论文中不包含其他个人或集体已经发表或撰写过的研究成果，也不包含为获得 *北京工商大学* 或其他教育机构的学位或证书而使用过的材料。对本文的研究做出重要贡献的个人和集体，均已在文中以明确的方式标明并表示谢意。本声明的法律后果完全由本人承担。]
      v(55pt)
      block([学位论文作者签名：#rule([],45pt)　签字日期：　　年　月　日])
      v(55pt)
      ctr(18pt,[学位论文版权使用授权书])
      v(21pt)
      [本人完全了解 *北京工商大学* 有关保留和使用学位论文的规定，即：研究生在校攻读学位期间学位论文所涉及的知识产权属于北京工商大学。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以采用影印、缩印或其它复制手段保存、汇编学位论文。（保密的学位论文在解密后适用本授权书）]
      v(54pt)
      block([学位论文作者签名：#rule([],70pt)　 导师签名：#rule([],70pt)])
      v(18pt)
      block([签字日期：　　年　月　日　　 签字日期：　　年　月　日])
      v(28pt)
      block([学位论文作者毕业后去向：])
      block([工作单位：#rule([],100pt)　电话：#rule([],85pt)])
      block([通讯地址：#rule([],100pt)　邮编：#rule([],85pt)])
    })
  }
  let foot(f)=context ctr(10.5pt,counter(page).display(f),f:roman)
  let heading-title(c)=block(width:100%,below:20pt,sticky:true,ctr(18pt,c,w:"bold"))
  let title-tag(x)=[#metadata(x)<btbu-front-toc>]
  let chapter=state("btbu-chapter",1)
  let app=state("btbu-app",false)
  let list-items(kind,label)=context {
    for el in query(figure.where(kind:kind)) {
      if el.caption!=none {
        let loc=el.location(); let ch=chapter.at(loc); let ix=counter(figure.where(kind:kind)).at(loc).first()
        let no=if app.at(loc){numbering("A1",ch,ix)}else{numbering("1.1",ch,ix)}
        block(width:100%,above:0pt,below:8pt,breakable:false,link(loc,[
          #label #no#h(.5em)#el.caption.body#box(width:1fr,repeat[.])#counter(page).at(loc).first()
        ]))
      }
    }
  }
  let front=s("abstract")!=[] or s("abstract-en")!=[] or s("symbols")!=[] or (not blind and s("acknowledgements")!=[])
  if front {
    set page(..sheet,numbering:"I",footer:foot("I"),footer-descent:3pt)
    counter(page).update(1)
    if not blind and s("acknowledgements")!=[] {
      title-tag([致谢]);heading-title([致　谢]);s("acknowledgements");next()
    }
    if s("abstract")!=[] {
      title-tag([摘要]);ctr(22pt,meta.title,w:"bold");v(55pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      [#pt(12pt,[摘要：],f:black,w:"bold")#s("abstract")]
      if kw("keywords_list").len()>0 {v(20pt);block([#pt(12pt,[关键词：],f:black,w:"bold")#kw("keywords_list").join("；")])}
      next()
    }
    if s("abstract-en")!=[] {
      title-tag([Abstract]);ctr(16pt,g("title_en"),f:latin-sans,w:"bold");v(43pt)
      set text(font:roman,lang:"en")
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      [*Abstract:* #s("abstract-en")]
      if kw("keywords_en_list").len()>0 {v(20pt);block([*Key words:* #kw("keywords_en_list").join("; ")])}
      next()
    }
    if s("body")!=[] {
      title-tag([目录]);ctr(16pt,[目　录],w:"bold");v(6pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      context {
        for e in query(<btbu-front-toc>) {
          block(width:100%,above:0pt,below:8pt,link(e.location(),[#e.value#box(width:1fr,repeat[.])#numbering("I",counter(page).at(e.location()).first())]))
        }
      }
      outline(title:none,depth:3,indent:12pt)
    }
    if g("illustration_lists")=="separate" {
      next();heading-title([插图清单]);list-items(image,[图])
      next();heading-title([附表清单]);list-items(table,[表])
    }
    if s("symbols")!=[] {next();heading-title([注释表]);s("symbols")}
    next()
  }
  let running=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),ctr(10.5pt,meta.title,f:song))
  set page(..sheet,margin:(left:30mm,right:25mm,top:80pt,bottom:72pt),header:running,header-ascent:2.6pt,footer:foot("1"),footer-descent:3pt,numbering:"1")
  counter(page).update(1)
  let circ(n)={
    if n<=20 {str.from-unicode(0x2460 + n - 1)}
    else if n<=35 {str.from-unicode(0x3251 + n - 21)}
    else if n<=50 {str.from-unicode(0x32B1 + n - 36)}
    else {[（#n）]}
  }
  set footnote(numbering:circ)
  set footnote.entry(indent:0pt)
  show footnote.entry: it=>context {
    let fn=it.note
    let seq=counter(footnote).at(fn.location()).first()
    set par(first-line-indent:0pt,hanging-indent:13.5pt,leading:4pt,spacing:4pt)
    set text(size:9pt,font:song,top-edge:9pt,bottom-edge:0pt)
    [#circ(seq)#h(.5em)#fn.body]
  }
  let nr(k)=if app.get(){numbering("A1",chapter.get(),k)}else{numbering("1.1",chapter.get(),k)}
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  set math.equation(numbering:k=>[(#numbering("1-1",chapter.get(),k))],number-align:right+horizon)
  show figure.where(kind:image):set figure(supplement:[图],numbering:nr)
  show figure.where(kind:table):set figure(supplement:[表],numbering:nr)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:song)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  show table:t=>context {
    let h=t.children.first(default:none)
    if h==none or h.func()!=table.header or t.children.any(x=>x.func()==table.hline) {t} else {
      let start=here().position()
      let continued=context {
        if here().page()>start.page {
          let owner=query(figure.where(kind:table)).filter(el=>{
            let pos=el.location().position()
            pos.page < start.page or (pos.page==start.page and pos.y <= start.y)
          }).last(default:none)
          if owner!=none {
            let loc=owner.location();let n=counter(figure.where(kind:table)).at(loc).first();let c=chapter.at(loc)
            let no=if app.at(loc){numbering("A1",c,n)}else{numbering("1.1",c,n)}
            ctr(10.5pt,[表 #no（续）],f:song)
          }
        }
      }
      let args=t.fields();let cs=args.remove("children")
      table(..args,table.header(table.cell(colspan:t.columns.len(),inset:0pt,block(height:15pt,width:100%,continued)),
        table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt),repeat:true),
        ..cs.slice(1),table.hline(stroke:.75pt))
    }
  }
  let ns(..n)={let v=n.pos();if v.len()==1{[第 #v.first() 章]}else{numbering("1.1",..v)}}
  set heading(numbering:ns)
  show heading: it=>context {
    let nums=counter(heading).at(it.location())
    let pre=if it.numbering==none{[]}else{numbering(it.numbering,..nums)}
    let label=if pre==[]{it.body}else{[#pre #it.body]}
    if it.level==1 {
      next()
      v(if app.get(){1pt}else if it.numbering!=none{9pt}else{3pt},weak:false)
      if it.numbering!=none{chapter.update(nums.first());reset()}
      if app.get() and pre!=[] {heading-title(pre);heading-title(it.body)}else{heading-title(label)}
    } else {
      block(width:100%,above:12pt,below:6pt,sticky:true,
        align(left,pt(if it.level==2{15pt}else{14pt},label,f:black,w:"bold")))
    }
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let heading-page(c)=heading(c,numbering:none)
  s("body")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading-page([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if s("appendix")!=[] {
    app.update(true);chapter.update(1);reset()
    let xs=nodes(s("appendix"));let first=xs.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first==none{heading-page([附录 A])}
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1 {[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if first==none{xs.join()}else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      xs.at(first);intro.join();xs.slice(first+1).join()
    }
  }
  if s("index")!=[] {heading-page([索引]);s("index")}
  let pub=if blind{s("blind_publications")}else{s("publications")}
  if (not blind and s("education")!=[]) or pub!=[] {
    next()
    show heading: hd=>block(width:100%,below:10pt,sticky:true,ctr(18pt,hd.body,w:"bold"))
    if not blind and s("education")!=[] {
      heading([教育经历],numbering:none);s("education")
      if pub!=[] {v(72pt)}
    }
    if pub!=[] {heading([在学期间发表的论文及科研成果清单],numbering:none);pub}
    if not blind and s("other")!=[] {v(15pt);heading([其他],numbering:none);s("other")}
  }else if not blind and s("other")!=[] {heading-page([其他]);s("other")}
}
