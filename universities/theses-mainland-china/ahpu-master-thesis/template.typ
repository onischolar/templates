#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let professional=g("degree_type")=="professional"
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let tx(c,size:12pt,font:cw,w:"regular")=text(c,size:size,font:font,weight:w)
  let title(c,size:16pt)=align(center,tx(c,size:size,font:ch,w:"bold"))
  let paper=(paper:"a4",margin:(x:31.75mm,top:27mm,bottom:30mm))
  let pb()=pagebreak(weak:true)
  let hdr=align(center,{tx([安徽工程大学硕士学位论文],size:10.5pt);v(3pt);line(length:100%,stroke:.48pt)})
  let folio(fmt)=context align(center,tx(counter(page).display(fmt),size:9pt))
  let plain(c)=page(..paper,header:none,footer:none,c)
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  if not blind{
    let field(c,size:15pt)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:size)))
    let nameset=(if professional{[校 内 导 师]}else{[指 导 教 师]},g("supervisor"))
    let major=(if professional{[专业学位类别]}else{[学 科（专业）]},g("major"))
    let research=(if professional{[研究方向（领域）]}else{[研 究 方 向]},g("research_field"))
    let fields=(( [论 文 作 者],who),nameset,..(if professional{(([校 外 导 师],g("supervisor_two")),)}else{()}),major,research)
    let topdata=grid(columns:(1fr,1fr),row-gutter:8pt,
      [分类号：#g("classification")],[学校代码：10363],[密　级：#g("secrecy")],[学　　号：#g("student_id")])
    page(paper:"a4",margin:(x:30mm,y:20mm),header:none,footer:none,
      fill:gradient.linear((rgb("#b0e6b5"),0%),(rgb("#d0f7d3"),32%),(rgb("#e0fde1"),49%),(rgb("#e0fde1"),100%),angle:90deg),{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      topdata;v(13mm)
      align(center,image("wordmark.png",alt:"安徽工程大学校徽及中英文校名",width:140mm));v(11mm)
      align(center,text([硕士学位论文],font:zh-sans,fill:rgb("#c70013"),size:38pt,weight:"bold"));v(10mm)
      grid(columns:(23mm,1fr),column-gutter:3mm,align:left+bottom,tx([题目],size:18pt,font:ch,w:"bold"),field(meta.title,size:18pt))
      v(18mm)
      align(center,block(width:137mm,grid(columns:(40mm,1fr),column-gutter:3mm,row-gutter:6pt,align:left+bottom,
        ..fields.map(((a,b))=>(tx(a,size:15pt),field(b))).flatten())))
      v(1fr)
      align(center,tx([论文提交日期：#if g("date")!=""{g("date")}else{[　　　年　　月　　日]}],size:14pt));v(10mm)
    })
    plain({
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      topdata;v(22mm)
      grid(columns:(32mm,1fr),row-gutter:13pt,align:left+bottom,[题　目：],field(meta.title,size:18pt),[英文并列题目：],field(g("title_en"),size:16pt))
      v(26mm)
      grid(columns:(43mm,1fr),row-gutter:11pt,align:left+bottom,
        ..((([学生姓名：],who),nameset,..(if professional{(([校外导师：],g("supervisor_two")),)}else{()}),
        (major.first(),(g("major"),g("major_code")).filter(x=>x!="").join("　")),research,([论文答辩日期：],g("defense_date")))
        .map(((a,b))=>(tx(a,size:14pt),field(b,size:14pt))).flatten()))
    })
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{plain({
      v(15mm);title([安徽工程大学学位论文原创性声明]);v(16mm)
      [本人郑重声明：我恪守学术道德，崇尚严谨学风。所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已明确注明和引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品及成果的内容。论文为本人亲自撰写，我对所写的内容负责，并完全意识到本声明的法律后果由本人承担。]
      v(30mm);align(right,stack(dir:ttb,spacing:16pt,[学位论文作者签名：　　　　　　　　],[日期：　　　年　　月　　日]))
    })}
    if g("license_pdf")!=""{oni-embed-pdf-pages(g("license_pdf"),pages:(1,))}
    else{plain({
      v(15mm);title([安徽工程大学学位论文版权使用授权书]);v(16mm)
      [学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅或借阅。本人授权安徽工程大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      v(15mm);[本学位论文属于]
      align(center,stack(dir:ttb,spacing:8pt,[保密 □，在　　　年解密后适用本版权书。],[不保密 □。]))
      v(20mm);grid(columns:(1fr,1fr),row-gutter:16pt,[学位论文作者签名：],[指导教师签名：],[日期：　　　年　月　日],[日期：　　　年　月　日])
    })}
  }
  let chnum=(a,..b)=>if b.pos().len()==0{[第#a#[]章]}else{numbering("1.1",a,..b)}
  set heading(numbering:chnum)
  show heading:h=>context{
    let d=h.depth
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    if d==1 and h.numbering!=none{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      pb()
    }
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    block(sticky:true,width:100%,above:if d==1{0pt}else{8pt},below:if d==1 and h.numbering!=none{80pt}else if d==2{11pt}else{8pt},
      align(if d==1{center}else{left},tx(p+h.body,size:if d==1{16pt}else if d==2{14pt}else{12pt},font:ch,w:"bold")))
  }
  if has("abstract") or has("abstract-en"){
    set page(..paper,header:hdr,header-ascent:9.5mm,numbering:"I",footer:folio("I"),footer-descent:12.5mm)
    counter(page).update(1)
    if has("abstract"){
      set text(size:14pt);set par(leading:7pt,spacing:7pt)
      title(meta.title);v(21pt);title([摘　要]);v(21pt);s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(21pt);[#tx([关键词：],font:ch,size:14pt,w:"bold")#meta.keywords_list.join("，")]}
      pb()
    }
    if has("abstract-en"){
      set text(size:14pt,font:latin-serif,lang:"en");set par(first-line-indent:(amount:1em,all:true),leading:7pt,spacing:7pt)
      if g("title_en")!=""{align(center,tx(upper(g("title_en")),size:16pt,font:latin-serif,w:"bold"));v(63pt)}
      align(center,tx([ABSTRACT],size:14pt,font:latin-serif,w:"bold"));v(42pt)
      s("abstract-en")
      if not blind{
        if g("author_en")!="" or g("major_en")!=""{align(right,[#g("author_en")#if g("major_en")!=""{[ (#g("major_en"))]}])}
        if g("supervisor_en")!=""{align(right,[Supervised by #g("supervisor_en")])}
      }
      if meta.keywords_en_list.len()>0{parbreak();[#strong[KEY WORDS: ]#lower(meta.keywords_en_list.join(", "))]}
    }
  }
  let body-nodes=if s("body").func()==[].func(){s("body").children}else{(s("body"),)}
  if body-nodes.any(x=>x.func()==heading and x.depth==1){
    set page(..paper,header:hdr,header-ascent:9.5mm,numbering:"i",footer:folio("i"),footer-descent:12.5mm)
    counter(page).update(1)
    title([目　录]);v(40pt);show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:4,indent:1.2em)
    if has("symbols"){pb();heading([符号说明],numbering:none);s("symbols")}
  }
  pb()
  set page(..paper,header:hdr,header-ascent:9.5mm,numbering:"1",footer:folio("1"),footer-descent:12.5mm)
  counter(page).update(1)
  let figfmt(n)={
    let k=counter(heading).get().first()
    numbering("1－1",calc.max(k,1),n)
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:figfmt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:figfmt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set text(size:10.5pt)
  show table.cell:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#figfmt(n))])
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if slot-has-title{
      for it in slot-nodes{
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    }else{heading([引言],numbering:none);s("introduction")}}
  s("body")
  let start(t)={pb();heading(t,numbering:none)}
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){start([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)}
  if has("appendix"){
    pb();counter(heading).update(0)
    set heading(numbering:(a,..b)=>if b.pos().len()==0{[附录 #numbering("A",a)]}else{numbering("A.1",a,..b)})
        show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let appfmt(n)=numbering("A－1",calc.max(counter(heading).get().first(),1),n)
    show figure.where(kind:image):set figure(numbering:appfmt)
    show figure.where(kind:table):set figure(numbering:appfmt)
    set math.equation(numbering:n=>[(#appfmt(n))])
    let nodes=if s("appendix").func()==[].func(){s("appendix").children}else{(s("appendix"),)}
    let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first==none{heading([附录 A],numbering:none,level:1);counter(heading).update(1);nodes.join()}
    else{
      let intro=nodes.slice(0,first)

      nodes.at(first);intro.join();nodes.slice(first+1).join()
    }
  }
  if not blind and has("publications"){start([攻读学位期间发表的学术论文目录]);s("publications")}
  if not blind and has("acknowledgements"){start([致谢]);s("acknowledgements")}
}
