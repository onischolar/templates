#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let printing=g("output-mode",d:"electronic")=="print"
  let named=not meta.is_blind
  let primary=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let trans=if named{g("author-translation")}else{""}
  let zh-name=if en{trans}else{primary}
  let en-name=if en{primary}else{trans}
  let zh-advisor=if named{if en{g("advisor-translation")}else{g("advisor")}}else{""}
  let en-advisor=if named{if en{g("advisor")}else{g("advisor-translation")}}else{""}
  let zh-dept=if en{g("department-translation")}else{g("department")}
  let en-dept=if en{g("department")}else{g("department-translation")}
  let zh-title=if en{g("title-translation")}else{meta.title}
  let en-title=if en{meta.title}else{g("title-translation")}
  let fs=12pt
  let lead=if g("line-spacing",d:"auto")=="2" or (g("line-spacing",d:"auto")=="auto" and en){15.6pt}else{8.7pt}
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let zh(c,kind:"serif")=oni-passage("zh-TW",c,kind:kind)
  let text-en(c)={set text(font:latin-serif,lang:"en");c}
  let center-line(c,size:12pt,bold:false,line-lead:lead)=block(width:100%,align(center,{
    set text(size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:line-lead,spacing:line-lead,justify:false)
    c
  }))
  let clean(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
  set document(title:meta.title,author:())
  set text(font:if en{latin-serif}else{zh-kai},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let date=g("publication-date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dates.first()) - 1911) 年 #str(int(dates.last())) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:30mm),numbering:none)
  // Official cover/title page in both languages. No school logo is distributed; users can add their authorized own mark.
  let cover()={
    let cl(c,size:16pt,bold:false)=center-line(c,size:size,bold:bold,line-lead:size*.725)
    if has(s("cover-logo")){align(center,s("cover-logo"));v(7pt)}
    zh(cl([國立中山大學#zh-dept],size:18pt),kind:"emph")
    zh(cl(zh-degree,size:18pt),kind:"emph")
    text-en(cl(en-dept,size:16pt))
    text-en(cl([National Sun Yat-sen University],size:16pt))
    text-en(cl(en-degree,size:16pt))
    v(1fr)
    zh(cl(zh-title,size:18pt,bold:true),kind:"emph")
    text-en(cl(en-title,size:16pt))
    v(1fr)
    if named{
      zh(cl([研究生：#zh-name],size:16pt),kind:"emph")
      text-en(cl(en-name,size:16pt))
      v(9pt)
      zh(cl([指導教授：#zh-advisor],size:16pt),kind:"emph")
      text-en(cl(en-advisor,size:16pt))
      v(1fr)
    }
    zh(cl(roc,size:16pt),kind:"emph")
    text-en(cl(western,size:16pt))
  }
  cover()
  next()
  if printing{cover();next()}
  set page(numbering:"i",number-align:center,footer-descent:5.77mm)
  counter(page).update(1)
  let draft-approval=has(g("committee")) or has(g("student-id"))
  let approval= named and (has(s("approval")) or draft-approval)
  if approval{
    [#metadata("nsysu-approval") <nsysu-approval>]
    if has(s("approval")){s("approval")}else{
      block(width:100%,height:230mm,stroke:.7pt,inset:3pt,
        block(width:100%,height:100%,stroke:.35pt,inset:10pt,{
          set text(size:14pt)
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)
          if en{
            center-line([Acceptance Certificate],size:18pt)
            center-line([National Sun Yat-sen University],size:16pt)
            v(1fr)
            [The undersigned, appointed by #en-dept, on #g("defense-date"), have examined the #en-degree presented by #en-name (Student ID: #g("student-id")) and certify that it is worthy of acceptance.]
          }else{
            zh(center-line([國立中山大學研究生學位論文審定書],size:18pt),kind:"emph")
            v(1fr)
            zh([本校 #zh-dept #if doctor{[博士班]}else{[碩士班]} 研究生 #zh-name（學號：#g("student-id")）所提出之論文：],kind:"emph")
          }
          v(5mm)
          zh(center-line(zh-title,size:15pt),kind:"emph")
          text-en(center-line(en-title,size:15pt))
          if not en{v(4mm);zh([於#g("defense-date")經本委員會審查並舉行口試，符合學位論文標準。],kind:"emph")}
          v(1fr)
          let sig(n)=block(width:100%,align(left,grid(columns:(1fr,24mm),align:left+bottom,column-gutter:2mm,n,line(length:24mm,stroke:.5pt))))
          [#if en{[Convener:]}else{[召集人：]} #sig(g("convener"))]
          v(6mm)
          let members=g("committee",d:"").split("\n").filter(has)
          grid(columns:(1fr,1fr),column-gutter:5mm,row-gutter:8mm,
            ..members.map(n=>sig(n)))
          v(1fr)
          [#if en{[Advisor:]}else{[指導教授：]} #sig(if en{en-advisor}else{zh-advisor})]
          v(1fr)
        }))
    }
    next()
  }
  if printing and named and has(s("authorization")){
    set page(numbering:none)
    s("authorization")
    next()
    set page(numbering:"i")
    counter(page).update(if approval{2}else{1})
  }
  let pre-title(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    pre-title(if en{[Acknowledgements]}else{zh([誌謝],kind:"emph")},listed:true)
    s("acknowledgements")
    next()
  }
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zabs=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
  if has(zabs){
    zh({
      title-heading(zh([摘　要],kind:"emph"),listed:true)
      zabs
      parbreak()
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([#strong[關鍵詞：]#kw])}
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      title-heading([Abstract],listed:true)
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([#strong[Keywords:] #keys.join(", ")])}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄],kind:"emph")},listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[Abstract]{if en{[Abstract (English)]}else{zh([英文摘要])}}else if e.body()==zh([摘　要],kind:"emph"){if en{[Abstract (Chinese)]}else{zh([中文摘要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    let marker=query(<nsysu-approval>).first(default:none)
    if marker!=none{
      block(width:100%,above:0pt,below:lead,
        link(marker.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
          [#if en{[Validation Letter]}else{[論文審定書]} #box(width:1fr,repeat[.])],
          numbering("i",counter(page).at(marker.location()).first()))))
    }
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c,listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Figures]}else{zh([圖次],kind:"emph")},figure.where(kind:image,outlined:true))
  listing(if en{[List of Tables]}else{zh([表次],kind:"emph")},figure.where(kind:table,outlined:true))
  if has(s("symbols")){
    title-heading(if en{[List of Symbols]}else{zh([符號說明])},listed:false)
    s("symbols")
    next()
  }
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:lead)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set align(if en{left}else{center})
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead - 2pt,below:lead - 2pt,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #n.first() ]}else{[第#numbering("一",n.first())章　]}}
    else if not en and g("heading-style",d:"decimal")=="chinese"{
      if n.len()==2{[第#numbering("一",n.last())節　]}else if n.len()==3{numbering("壹、",n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}else if n.len()==4{numbering("一、",n.last())}else if n.len()==5{numbering("（一）",n.last())}else{numbering("1.",n.last())}
    }else{numbering("1.1",..n)}
  },supplement:if en{[Chapter]}else{[章]})
  {
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let groups=()
    let header=none
    let body=()
    let lead-in=()
    let nodes=s("body").at("children",default:(s("body"),))
    let blank(n)=n in ([],[ ]) or n.func()==parbreak
    for e in nodes{
      if top(e){
        let k=body.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let marker=if k!=none and k.last().func()==(context []).func(){body.slice(k.first())}else{()}
        if marker.len()>0{body=body.slice(0,k.first())}
        if header!=none or body.any(x=>not blank(x)){groups.push((header,lead-in,body))}
        header=e
        lead-in=marker
        body=()
      }else{body.push(e)}
    }
    if header!=none or body.len()>0{groups.push((header,lead-in,body))}
    for (i,(hd,markers,content)) in groups.enumerate(){
      if hd!=none{
        if i>0{next()}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    title-heading(if en{[References]}else{zh([參考文獻],kind:"emph")})
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:2em,entry-spacing:lead)}else{clean(s("bib_manual"))}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{if en{[Appendix #numbering("A",ns.pos().first()) ]}else{[附錄 #numbering("A",ns.pos().first())　]}}else{numbering("A.1",..ns.pos())},supplement:if en{[Appendix]}else{[附錄]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):hd=>{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      hd
    }
    let a=s("appendix")
    let cs=a.at("children",default:(a,))
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if cs.any(top){
      let i=cs.position(top)
      let prefix=cs.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      cs.at(i)
      prefix.join()
      cs.slice(i+1).join()
    }else{heading(level:1,if en{[Supplementary Data]}else{[補充資料]});a}
  }
  if named and has(s("vita")){
    next()
    set page(numbering:none)
    title-heading(if en{[Curriculum Vitae]}else{zh([簡歷])},listed:false)
    s("vita")
  }
  if printing{next();set page(numbering:none);v(1pt)}
}
