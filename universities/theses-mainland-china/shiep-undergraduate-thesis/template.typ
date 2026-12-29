#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={

  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=meta.at(k,default:"")
  let private(k)=if named{g(k)}else{""}
  let take(k)=slots.at(k,default:[])
  let serif=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:25mm),numbering:none)
  let heading-text(t,size:15pt)=align(center,text(font:sans,size:size,weight:"bold",t))
  let chapter(..a)={
    let n=a.pos()
    if n.len()==1 {[第#numbering("一",n.first())章]}
    else if n.len()==4 {numbering("A",n.last())}
    else if n.len()>=5 {numbering("a",n.last())}
    else {numbering("1.1",..n)}
  }
  let skip()=pagebreak(weak:true)
  let chap-fig(n)=[#calc.max(1,counter(heading).get().at(0,default:1))-#n]
  let title-bar=align(center,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.75pt),align(center,text(font:serif,size:9pt,meta.title))))
  let foot= context align(center,text(font:latin-serif,size:9pt)[- #counter(page).display("1") -])
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:27pt,spacing:27pt,first-line-indent:(amount:24pt,all:true))
  page(..sheet,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    v(27pt)
    heading-text([上海电力大学],size:42pt)
    v(42pt)
    heading-text([本科毕业设计（论文）],size:36pt)
    v(90pt)
    align(center,image("cover-emblem.png",alt:"上海电力大学校徽",width:136.5pt))
    v(28pt)
    pad(left:33pt,right:33pt,block(width:100%,{
      let blank(x)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),above:0pt,below:0pt,if x==""{[#h(1em)]}else{x})
      set text(font:serif,size:14pt)
      grid(columns:(86pt,1fr),row-gutter:10pt,align:left+bottom,
        [题　　目：],blank(meta.title),
        [学院（部）：],g("college"),
        [专　　业：],blank(g("major")),
        [年　　级：],blank(private("grade")),
        [学生姓名：],grid(columns:(1fr,38pt,76pt),align:left+bottom,blank(names.join("、")),[学号：],blank(private("student_id"))),
        [指导教师：],blank(private("advisor")),
      )
      v(16pt)
      align(right,if private("date")==""{[年　　月　　日]}else{private("date")})
    }))
  })
  if named {
    page(..sheet,header:none,footer:none,{
      set text(size:14pt)
      set par(leading:17.2pt,spacing:17.2pt,first-line-indent:(amount:28pt,all:true))
      v(15pt)
      align(center,text(size:18pt)[上海电力大学])
      v(29pt)
      align(center,text(size:18pt)[本科毕业设计（论文）原创性声明])
      v(54pt)
      [本人郑重申明：本人所呈交的毕业论文，是在指导老师的指导下独立进行研究所取得的成果。论文中凡引用他人已经发布或未发表的成果、数据、观点等，均已明确注明出处。论文中除已经注明引用的内容外，不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究成果做出重要贡献的个人和集体，均已在论文中以明确的方式标明。]
      parbreak()
      [本声明的法律责任由本人承担。]
      v(43pt)
      align(center,[论文作者签名：　　　　　日期：])
    })
    page(..sheet,header:none,footer:none,{
      set text(size:14pt)
      set par(leading:17.2pt,spacing:17.2pt,first-line-indent:(amount:28pt,all:true))
      v(78pt)
      align(center,text(size:18pt)[上海电力大学])
      v(29pt)
      align(center,text(size:18pt)[本科毕业设计（论文）使用授权声明])
      v(54pt)
      [本人在指导老师的指导下所完成的论文及相关的资料，知识产权归属上海电力大学。本人完全了解上海电力大学有关保存、使用毕业论文的规定，同意学校保存或向国家有关部门或机构送交论文的纸质版或电子版，允许论文被查阅或借阅。本人授权上海电力大学可以将本毕业论文的全部或部分内容编入有关数据库进行检索，可以采用任何复制手段保存或编汇本毕业论文。如果发表相关成果，一定征得指导教师同意，且第一署名单位为上海电力大学。本人毕业后使用毕业论文或与该论文直接相关的学术论文或成果时，第一署名单位仍然为上海电力大学。]
      v(31pt)
      align(center,[论文作者签名：　　　　　日期：])
      v(23pt)
      align(center,[指导教师签名：　　　　　日期：])
    })
  }
  for (en,abs,kw) in ((false,"abstract",meta.keywords_list),(true,"abstract-en",meta.keywords_en_list)) {
    if take(abs)!=[] {
      page(..sheet,header:title-bar,header-ascent:10%,footer:none,{
        set text(font:if en{latin-serif+zh-serif}else{serif},lang:if en{"en"}else{"zh"})
        set par(leading:if en{13pt}else{34.8pt},spacing:if en{13pt}else{34.8pt})
        v(20pt)
        if en and g("title_en")!="" {
          align(center,text(font:latin-serif,size:18pt,weight:"bold",g("title_en")))
          v(15pt)
        }
        if en {align(center,text(font:latin-serif,size:15pt,weight:"bold")[Abstract])}
        else {heading-text([摘　要])}
        v(15pt)
        take(abs)
        if kw.len()>0 {
          v(12pt)
          block(width:100%,{
            set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
            if en{strong([Key Words: ])}else{text(font:sans,weight:"bold")[关键词：]}
            kw.join(if en{"; "}else{"；"})
          })
        }
      })
    }
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  if nodes(slots.body).any(c=>c.func()==heading) {
    page(..sheet,header:title-bar,header-ascent:10%,footer:none,{
      heading-text([目录])
      v(15pt)
      show outline.entry:set text(size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      outline(title:none,depth:3,indent:11pt)
    })
  }
  set page(..sheet,header:title-bar,header-ascent:10%,footer:foot,footer-descent:16%)
  counter(page).update(1)
  set heading(numbering:chapter)
  show heading:it=>{
    let number=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(1em)]}
    if it.level==1 and it.numbering!=none {
      skip()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(sticky:true,width:100%,above:if it.level==1{0pt}else{11pt},below:if it.level==1{11pt}else{5.2pt},
      align(if it.level==1{center}else{left},pad(left:if it.level>2{24pt}else{0pt},
        text(font:sans,weight:"bold",size:(15pt,14pt,12pt).at(calc.min(2,it.level - 1)))[#number#it.body])))
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:chap-fig)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chap-fig)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt)
  show figure.caption:set align(center)
  show table:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#calc.max(1,counter(heading).get().at(0,default:1))-#n)])
  slots.body
  if named and take("acknowledgements")!=[] {skip();heading([致谢],numbering:none);take("acknowledgements")}
  if slots.bibliography not in (none,[]) {
    skip()
    heading([参考文献],numbering:none)
    set text(size:10.5pt)
    slots.at("bib_manual",default:none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if take("appendix")not in (none,[],[ ]) {pagebreak(weak:true);render-appendix(take("appendix"))}
}
