#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let degree=g("degree")
  let doctor=degree.starts-with("doctor")
  let kind=if doctor{"博士"}else{"硕士"}
  let cover-color=if doctor{black}else{rgb("9c161d")}
  let category=if degree.ends-with("professional"){"专业学位"}else if degree.ends-with("interdisciplinary"){"学科交叉"}else if degree.ends-with("equivalent"){"同等学力申请"+kind+"学位"}else if degree.ends-with("engineering"){"工程硕博士培养改革专项"}else{"学术学位"}
  let english=g("heading_style")=="english" or meta.lang.starts-with("en")
  let humanities=g("heading_style")=="humanities" and not english
  let sheet=(paper:"a4",margin:25mm)
  let cover-sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.75mm))
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  let parts=seq(slots.body)
  let heads=parts.any(x=>x!=none and x.func()==heading)
  let work=parts.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let serif=if english{latin-serif}else{zh-serif}
  let sans=if english{latin-serif}else{zh-sans}
  let center-text(t,size:15pt,font:zh-sans,bold:true,fill:black)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"},fill:fill)
  }))
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none and f.caption!=none{
      let number=numbering(f.numbering,..f.counter.at(f.location()))
      let fp=oni-parts(f)
      if english{center-text([Tab. #number #f.caption.body (continued)],size:10.5pt,font:latin-serif,bold:false)}else{
        center-text([续表 #number #f.caption.body],size:10.5pt,font:zh-serif,bold:false)
        if fp!=none and fp.translated not in (none,[]){center-text([Tab. #number #fp.translated (continued)],size:10.5pt,font:latin-serif,bold:false)}
      }
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(translated:if english{(:)}else{(image:[Fig.],table:[Tab.])},layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:8pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:8pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:serif,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if name==""{()}else{(name,)})
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(x)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:3pt),align(left,x))
  page(..cover-sheet,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:15pt,fill:cover-color)
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:3pt,row-gutter:10pt,align:left+top,
      [分类号：],g("clc"),[单位代码：],[10422],
      [密　级：],g("confidentiality"),[学　　号：],if meta.is_blind{""}else{g("student_id")})
    v(10mm)
    align(center,image(if doctor{"assets/doctoral-wordmark.jpg"}else{"assets/masters-wordmark.jpg"},width:86mm,alt:"山东大学 Shandong University"))
    v(10mm)
    center-text(kind+"学位论文",size:58.5pt,font:zh-sans,fill:cover-color)
    v(3pt)
    center-text(if doctor{"Dissertation for Doctoral Degree"}else{"Thesis for Master Degree"},size:16pt,font:latin-serif,bold:false,fill:cover-color)
    center-text("（"+category+"）",size:22pt,font:zh-sans,bold:false,fill:if doctor and category!="学术学位"{rgb("9c161d")}else{cover-color})
    if degree.ends-with("engineering"){center-text("学位论文类型："+g("engineering_type"),size:18pt,fill:cover-color)}
    v(12pt)
    align(left,text(if degree.ends-with("engineering"){[题目：]}else{[论文题目：]},size:15pt))
    center-text(meta.title,size:18pt,font:zh-sans,fill:black)
    if g("title_en")!=""{v(7pt);center-text(g("title_en"),size:16pt,font:latin-serif,bold:false)}
    v(17mm)
    if not meta.is_blind{
      let fs=(([作 者 姓 名],name),([培 养 单 位],g("department")),([培 养 方 式],g("training")),([专 业 名 称],g("major")),([指 导 教 师],g("supervisor")),([合 作 导 师],g("co_supervisor")))
      align(center,block(width:117mm,grid(columns:(39mm,1fr),column-gutter:4pt,row-gutter:7pt,align:left+top,..fs.map(((k,v))=>(k,field(v))).flatten())))
      v(1fr)
      center-text(g("date"),size:16pt,font:zh-serif,bold:false,fill:cover-color)
    }
  })
  if not meta.is_blind and (name!="" or has("declaration") or has("authorization")){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(font:zh-serif,size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
      v(18pt)
      center-text([原 创 性 声 明],size:16pt,bold:false,font:zh-serif)
      v(18pt)
      if has("declaration"){s("declaration")}else{[本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的科研成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律责任由本人承担。]}
      v(28pt)
      align(left,[论文作者签名：　　　　　日期：])
      v(44pt)
      center-text([关于学位论文使用授权的声明],size:16pt,bold:false,font:zh-serif)
      v(20pt)
      if has("authorization"){s("authorization")}else{[本人同意学校保留或向国家有关部门或机构送交论文的印刷件和电子版，允许论文被查阅和借阅；本人授权山东大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存论文和汇编本学位论文。]
      [（保密论文在解密后应遵守此规定）]}
      v(30pt)
      align(left,[论文作者签名：　　　　导师签名：　　　　日期：])
    })
  }
  let head=block(width:100%,{
    center-text(if english{if doctor{"Doctor's thesis of Shandong University"}else{"Master's thesis of Shandong University"}}else{"山东大学"+kind+"学位论文"},size:10.5pt,font:serif,bold:false)
    v(1pt)
    line(length:100%,stroke:.5pt)
  })
  let folio(fmt)=context center-text(numbering(fmt,counter(page).get().first()),size:9pt,font:latin-serif,bold:false)
  let title(t,size:15pt,font:sans,listed:true)={
    show heading:it=>center-text(it.body,size:size,font:font)
    heading(t,numbering:none,outlined:listed)
  }
  let concl=if english{[Conclusion]}else{[结　论]}
  let bibtitle=if english{[Reference]}else{[参考文献]}
  let acktitle=if english{[Acknowledgments]}else{[致　谢]}
  let apptitle=if english{[Appendix]}else{[附　录]}
  let pubtitle=if english{[Catalogue of academic papers published during degree study]}else{[攻读学位期间发表的学术论文目录]}
  if has("abstract") or has("abstract-en") or heads{
    set page(..sheet,header:head,header-ascent:10mm,footer:folio("I"),footer-descent:7mm,numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      v(30pt)
      title([摘　要],font:zh-sans)
      v(25pt)
      set text(font:zh-serif,size:12pt)
      s("abstract")
      if meta.keywords_list.len()>0{block({set par(first-line-indent:0pt);strong([关键词：]);meta.keywords_list.join("；")})}
      if has("abstract-en") or heads{next()}
    }
    if has("abstract-en"){
      v(30pt)
      title([ABSTRACT],font:latin-serif)
      v(25pt)
      set text(font:latin-serif,lang:"en",size:12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{block({set par(first-line-indent:0pt);strong([Key words: ]);meta.keywords_en_list.join("; ")})}
      if heads{next()}
    }
    if heads{
      v(30pt)
      title(if english{[CONTENTS]}else{[目　录]},size:22pt,listed:false)
      v(28pt)
      show outline.entry:set text(font:serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      next()
      v(30pt)
      title(if english{[目　录]}else{[CONTENTS]},size:22pt,font:if english{zh-sans}else{latin-serif},listed:false)
      v(28pt)
      context{
        let all-heads=query(heading.where(outlined:true)).filter(h=>h.level <= 3)
        let user-heads=if has("toc-other"){seq(s("toc-other")).filter(h=>h!=none and h.func()==heading)}else{()}
        let start=query(<sdu-body-start>).first(default:none)
        let ap=query(<sdu-app-start>).first(default:none)
        let fixed=(( [摘　要],if english{[摘要]}else{[Chinese abstract]}),([ABSTRACT],if english{[ABSTRACT]}else{[English abstract]}),(concl,if english{[结　论]}else{[Conclusion]}),(bibtitle,if english{[参考文献]}else{[Reference]}),(acktitle,if english{[致　谢]}else{[Acknowledgments]}),(apptitle,if english{[附　录]}else{[Appendix]}),(pubtitle,if english{[攻读学位期间发表的学术论文目录]}else{[Catalogue of academic papers published during degree study]}))
        let norm(c)=plain(c).replace("　","").replace(" ","")
        let fixed-for(h)=fixed.find(x=>norm(x.first())==norm(h.body))
        let translatable=all-heads.filter(h=>fixed-for(h)==none)
        let paired=user-heads.len()==translatable.len() and user-heads.enumerate().all(((i,h))=>h.at("depth",default:1)==translatable.at(i).level)
        set text(font:if english{zh-serif}else{latin-serif},size:12pt)
        set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
        if has("toc-other") and not paired{
          block(width:100%,above:3pt,below:6pt,text(size:10.5pt,font:if meta.lang.starts-with("zh"){zh-serif}else{latin-serif},
            if meta.lang.starts-with("zh"){[译目录标题须与相应正文标题的数量及层级一致；未匹配项暂显示正文标题。]}else{[Translated contents headings must match the number and levels of the source headings. Unmatched titles are shown in their original language.]}))
        }
        for h in all-heads{
          let n=counter(heading).at(h.location())
          let fixed-item=fixed-for(h)
          let title=if fixed-item!=none{fixed-item.last()}else if paired{user-heads.at(translatable.position(x=>x.location()==h.location())).body}else{h.body}
          let appendix=ap!=none and h.location().page()>=ap.location().page()
          let prefix=if h.numbering==none{[]}else if appendix and n.len()==1{[#if english{[附录]}else{[Appendix]} #numbering("A",n.first())#box(width:.5em)]}else if appendix{[#numbering("A.1",..n)#box(width:.5em)]}else if english{[#numbering("1.1",..n)#box(width:.5em)]}else if n.len()==1{[Chapter #n.first()#box(width:.5em)]}else if humanities and n.len()==2{[Section #n.last()#box(width:.5em)]}else{[#numbering("1.1",..n)#box(width:.5em)]}
          let p=counter(page).at(h.location()).first()
          let page=if start!=none and h.location().page() < start.location().page(){numbering("I",p)}else{str(p)}
          block(width:100%,above:8pt,below:8pt,pad(left:(h.level - 1)*1em,link(h.location(),[#prefix#title#box(width:1fr,repeat[.])#page])))
        }
      }
      next()
    }
  }
  set page(..sheet,header:if work{head}else{none},header-ascent:10mm,footer:if work{folio("1")}else{none},footer-descent:7mm,numbering:if work{"1"}else{none})
  if work{counter(page).update(1);[#metadata(none)<sdu-body-start>]}
  let heading-num(..ns)={
    let n=ns.pos()
    let k=n.last()
    if humanities{
      if n.len()==1{[第#numbering("一",k)章]}else if n.len()==2{[第#numbering("一",k)节]}else if n.len()==3{numbering("一、",k)}else{numbering("（一）",k)}
    }else if english and n.len()==1{[Chapter #k]}else{numbering("1.1",..n)}
  }
  set heading(numbering:heading-num)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:30pt,below:20pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set align(if humanities{center}else{left})
  show heading.where(level:2):set block(above:18pt,below:12pt,sticky:true)
  let num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:if english{[Fig.]}else{[图]},numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Tab.]}else{[表]},numbering:num,gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:n=>[(#num(n))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  let conclusion=false
  for x in parts{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{next()}
      v(30pt)
      first=false
      reset()
      conclusion=plain(x.body) in ("结论","结　论","结 论","Conclusion","CONCLUSION")
    }
    if x.func()==heading and conclusion{
      set heading(numbering:none)
      x
    }else{x}
  }
  let end(t)={next();v(30pt);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end(bibtitle)
    render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:5pt)
  }
  if not meta.is_blind and has("acknowledgements"){end(acktitle);s("acknowledgements")}
  if has("appendix"){
    next()
    v(30pt)
    [#metadata(none)<sdu-app-start>]
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#if english{[Appendix]}else{[附录]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let appnum(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:appnum)
    show figure.where(kind:table):set figure(numbering:appnum)
    set math.equation(numbering:n=>[(#appnum(n))])
    let ap=seq(s("appendix"))
    reset()
    if not ap.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([#apptitle A],numbering:none,outlined:true);counter(heading).update(1)}
    for x in ap{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if not meta.is_blind and has("publications"){end(pubtitle);s("publications")}
}
