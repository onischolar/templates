#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let visible=not meta.is_blind
  let g(k,d:"")=meta.at(k,default:d)
  let personal(k)=if visible{g(k)}else{""}
  let authors=if visible{meta.authors}else{()}
  let names=authors.map(a=>a.name)
  let names-en=authors.map(a=>a.at("name_en",default:a.name))
  let side=g("manuscript_language",d:"zh")=="en"
  let serif=if side{latin-serif+zh-serif}else{zh-serif+latin-serif}
  let sans=if side{zh-strong}else{zh-sans+latin-sans}
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:28mm,bottom:26mm),numbering:none)
  let titlebar=[上海交通大学学位论文]
  let block-title(c,size:16pt)=align(center,text(font:sans,weight:"bold",size:size,c))
  let take(k)=slots.at(k,default:[])
  let skip()=pagebreak(weak:true)
  let field(l,v)=(text(font:zh-sans,weight:"bold",l),v)
  let seal="university-seal.png"
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:if side{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:21pt,all:true),justify:true)
  page(..sheet,margin:(left:30mm,right:30mm,top:25.4mm,bottom:26mm),header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    align(center,image(seal,alt:"上海交通大学校徽",width:89pt))
    v(34pt)
    align(center,text(font:zh-sans,size:18pt,titlebar))
    v(88pt)
    align(center,text(font:zh-sans,size:22pt,weight:"bold",meta.title))
    v(106pt)
    align(center,block(width:330pt,{
      set text(size:14pt,font:zh-serif+latin-serif)
      grid(columns:(104pt,1fr),row-gutter:11pt,align:(right,left),
        ..(
          field([姓　　名：],names.join("　")),field([学　　号：],personal("student_id")),
          field([导　　师：],personal("advisor")),field([学　　院：],personal("college")),
          field([专业名称：],g("major")),field([申请学位层次：],[学士]),
        ).flatten())
    }))
    v(1fr)
    align(center,text(size:14pt,if personal("date_zh")==""{[　年　月]}else{personal("date_zh")}))
    v(24pt)
  })
  if g("title_en")!="" {
    page(..sheet,header:none,footer:none,{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      set text(font:latin-serif+zh-serif,size:14pt,lang:"en")
      v(35pt)
      align(center,[A Dissertation Submitted to])
      v(18pt)
      align(center,[Shanghai Jiao Tong University for the Degree of Bachelor])
      v(105pt)
      align(center,text(size:21pt,weight:"bold",g("title_en")))
      v(87pt)
      if visible {
        align(center,[Author: #names-en.join(", ")])
        v(11pt)
        align(center,[Supervisor: #personal("advisor_en")])
      }
      v(91pt)
      align(center,[
        #if personal("college_en")!="" {[#personal("college_en")#linebreak()]}
        Shanghai Jiao Tong University#linebreak()
        Shanghai, P.R.China#linebreak()
        #personal("date_en")
      ])
    })
  }
  if visible {
    page(..sheet,header:none,footer:none,{
      set par(first-line-indent:(amount:24pt,all:true),leading:7.5pt,spacing:7.5pt)
      set text(font:zh-serif+latin-serif,lang:"zh")
      block-title([上海交通大学]);v(13pt);block-title([学位论文原创性声明]);v(14pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，已在文中以适当方式予以致谢。若在论文撰写过程中使用了人工智能工具，本人已遵循《上海交通大学关于在教育教学中使用 AI 的规范》，确保人工智能生成内容的应用场景、引用范围及标注方式均符合规定，并杜绝学术不端行为。本人完全知晓本声明的法律后果由本人承担。]
      v(15pt);align(right,[学位论文作者签名：　　　　　　#linebreak()日期：　　年　月　日　　])
      v(29pt)
      block-title([上海交通大学]);v(13pt);block-title([学位论文使用授权书]);v(14pt)
      [本人同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。]
      v(9pt)
      [本学位论文属于：]
      parbreak()
      [□ 公开论文]
      parbreak()
      [□ 内部论文，保密 □1 年 / □2 年 / □3 年，过保密期后适用本授权书。]
      parbreak()
      [□ 秘密论文，保密　年（不超过 10 年），过保密期后适用本授权书。]
      parbreak()
      [□ 机密论文，保密　年（不超过 20 年），过保密期后适用本授权书。]
      align(center,[（请在以上方框内选择打“√”）])
      v(14pt)
      grid(columns:(1fr,1fr),inset:3pt,
        [学位论文作者签名：],[指导教师签名：],
        [日期：　　年　月　日],[日期：　　年　月　日])
    })
  }
  let footer-mark(pattern)=context align(center,text(font:latin-serif,size:9pt,counter(page).display(pattern)))
  let running(chapter:none)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:2pt),{
    set text(font:zh-serif+latin-serif,size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if chapter==none {titlebar}else{grid(columns:(1fr,1fr),column-gutter:7pt,align:(left,right),titlebar,chapter)}
  })
  set page(..sheet,numbering:"I",header-ascent:25%,header:running(),footer:footer-mark("I"))
  counter(page).update(1)
  let front-title(t)={
    show heading.where(numbering:none):it=>block(sticky:true,width:100%,above:0pt,below:18pt,block-title(it.body))
    heading(t,numbering:none)
  }
  for (en,k,t,kw) in (
    (false,"abstract",[摘　要],meta.keywords_list),
    (true,"abstract-en",[ABSTRACT],meta.keywords_en_list),
  ) {
    if take(k)!=[] {
      front-title(t)
      set text(lang:if en{"en"}else{"zh"})
      take(k)
      if kw.len()>0 {
        v(9pt)
        strong(if en{[KEY WORDS: ]}else{[关键词：]})
        kw.join(if en{"; "}else{"；"})
      }
      skip()
    }
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  if nodes(slots.body).any(c=>c.func()==heading) or take("abstract")!=[] or take("abstract-en")!=[] {
    block-title(if side{[CONTENTS]}else{[目　录]})
    v(15pt)
    show outline.entry:set text(size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:10.5pt)
    skip()
  }
  if take("symbols")!=[] {
    front-title(if side{[SYMBOLS AND MARKS]}else{[符号说明]})
    take("symbols")
    skip()
  }
  let num(..a)={
    let n=a.pos()
    if n.len()>1{numbering("1.1",..n)}
    else if side{
      let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
      [Chapter #words.at(n.first() - 1,default:str(n.first()))]
    }
    else{[第#numbering("一",n.first())章]}
  }
  let running-chapter=context {
    let h=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).last(default:none)
    let c=if h==none{none}else if h.numbering==none{h.body}else{
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    }
    running(chapter:c)
  }
  set page(..sheet,numbering:"1",header-ascent:25%,header:running-chapter,footer:footer-mark("1"))
  counter(page).update(1)
  set heading(numbering:num)
  show heading:it=>{
    let number=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(.53em)]}
    if it.level==1 and it.numbering!=none {
      skip()
      v(if side{58pt}else{44pt})
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(width:100%,sticky:true,above:if it.level==1{40pt}else{14pt},below:if it.level==1 and it.numbering!=none{78pt}else if it.level==1{32pt}else{8pt},
      align(if it.level==1{center}else{left},text(font:sans,size:(16pt,14pt,12pt).at(calc.min(2,it.level - 1)),weight:"bold")[#number#it.body]))
  }
  let chapter-figure(n)=[#calc.max(1,counter(heading).get().at(0,default:1))-#n]
  show figure.where(kind:image):set figure(supplement:if side{[Fig.]}else{[图]},numbering:chapter-figure)
  show figure.where(kind:table):set figure(supplement:if side{[Table]}else{[表]},numbering:chapter-figure)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  set math.equation(numbering:n=>[(#calc.max(1,counter(heading).get().at(0,default:1))-#n)])
  slots.body
  let section(l,contents)={
    skip()
    heading(l,numbering:none)
    contents
  }
  if slots.bibliography not in (none,[]) {
    section(if side{[REFERENCES]}else{[参考文献]},
      {render-bib(slots.at("bib_manual", default: none),leading:6pt,entry-spacing:6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}})
  }
  if visible and take("acknowledgements")!=[] {
    section(if side{[ACKNOWLEDGEMENTS]}else{[致谢]},take("acknowledgements"))
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if side{"Appendix "}else{"附录 "}) + numbering("A",ns.first()) + " " }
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
  if visible and take("achievements")!=[] {
    section(if side{[ACADEMIC ACHIEVEMENTS]}else{[攻读学位期间取得的研究成果]},take("achievements"))
  }
  if take("extended-abstract-en")!=[] {
    skip()
    counter(page).update(1)
    section([EXTENDED ABSTRACT],take("extended-abstract-en"))
  }
}
