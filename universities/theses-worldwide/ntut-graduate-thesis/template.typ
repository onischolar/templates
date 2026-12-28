#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士學位論文"}else{"碩士學位論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Dissertation"}
  let mode=g("output-mode",d:"electronic")
  let printing=mode!="electronic"
  let mirror=mode=="duplex"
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
  let lead=8.7pt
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
  let roc=if valid{[中 華 民 國 #str(int(dates.first()) - 1911).clusters().map(x=>"〇一二三四五六七八九".clusters().at(int(x))).join() 年 #numbering("一",int(dates.last())) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  let wm=if has(s("watermark")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    align(center+horizon,s("watermark"))
  }else{none}
  let blank()={v(1pt);pagebreak(weak:false)}
  set page(paper:"a4",margin:(top:25mm,bottom:27.5mm,left:25mm,right:25mm),numbering:none,background:none)
  let cover()={
    let cl(c,size:24pt,bold:true)=center-line(c,size:size,bold:bold,line-lead:size*.725)
    if en{
      text-en(cl([National Taipei University of Technology],size:24pt))
      text-en(cl(en-dept,size:24pt,bold:false))
      text-en(cl(en-degree,size:24pt,bold:false))
    }else{
      zh(cl([國立臺北科技大學],size:24pt),kind:"emph")
      zh(cl(zh-dept,size:24pt),kind:"emph")
      zh(cl(zh-degree,size:24pt),kind:"emph")
    }
    v(1fr)
    if en{text-en(cl(en-title,size:24pt,bold:false))}else{zh(cl(zh-title,size:24pt),kind:"emph");if has(en-title){text-en(cl(en-title,size:22pt))}}
    v(2fr)
    if named{
      if en{text-en(cl([#if doctor{[Doctoral]}else{[Master’s]} Candidate: #en-name],size:18pt,bold:false))}else{zh(cl([研究生：#zh-name],size:18pt),kind:"emph")}
      v(1fr)
      if en{text-en(cl([Advisor: #en-advisor],size:18pt,bold:false))}else{zh(cl([指導教授：#zh-advisor],size:18pt),kind:"emph")}
      v(.5fr)
    }
    if en{text-en(cl([Date: #western],size:18pt,bold:false))}else{zh(cl(roc,size:18pt),kind:"emph")}
  }
  if printing{cover();next();blank()}
  set page(background:wm)
  cover()
  next()
  set page(background:none)
  if mirror{blank()}
  if named and has(s("approval")){s("approval");next()}
  set page(numbering:"i",number-align:center,footer-descent:7mm,background:wm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    v(20.7pt)
    show heading:set block(above:0pt,below:lead + 20.7pt,sticky:true)
    show heading:set text(size:20pt,weight:"bold")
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
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([關鍵詞：#kw]);v(lead)}
      zabs
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      title-heading([Abstract],listed:true)
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([Keywords: #keys.join(", ")]);v(lead)}
      eabs
    })
    next()
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([誌　謝],kind:"emph")},listed:true)
    s("acknowledgements")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄],kind:"emph")},listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[Abstract]{if en{[English Abstract]}else{zh([英文摘要])}}else if e.body()==zh([摘　要],kind:"emph"){if en{[Chinese Abstract]}else{zh([中文摘要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>2{
    title-heading(c,listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Tables]}else{zh([表目錄],kind:"emph")},figure.where(kind:table,outlined:true))
  listing(if en{[List of Figures]}else{zh([圖目錄],kind:"emph")},figure.where(kind:image,outlined:true))
  set page(numbering:"1",footer:context{
    let p=here().page()
    let ends=query(<ntut-table-end>)
    if ends.any(m=>m.value.page()<=p and p < m.location().page()){
      place(top+right,dy:-6pt,text(size:10pt,if en{[(continued on next page)]}else{[（續下頁）]}))
    }
    align(center,text(font:latin-serif,counter(page).display("1")))
  })
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:if en{[. ]}else{[ ]})
  show figure.where(kind:image):set figure.caption(position:bottom,separator:if en{[. ]}else{[ ]})
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):f=>context{
    let body=f.body.fields().at("children",default:(f.body,)).first()
    let w=calc.min(160mm,measure(body,width:160mm).width)
    if w > 0pt{show figure.caption:c=>block(width:100%,sticky:false,align(center,block(width:w,align(center,c)))) ; f}else{f}
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let head=t.fields().at("children",default:()).first(default:none)
    let w=calc.min(160mm,measure(t,width:160mm).width)
    show figure.caption:c=>block(width:100%,sticky:true,align(center,block(width:if w > 0pt{w}else{160mm},align(center,c))))
    if f.caption==none or head==none or head.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let width=160mm
      let w=measure(t,width:width).width
      let num-cols=t.columns.len()
      let rows=t.children.slice(1)
      let body-of(x)=if x.func()==table.cell{x.body}else{x}
      let heads=head.children
      let col-widths=range(num-cols).map(k=>{
        let values=rows.enumerate().filter(x=>calc.rem(x.first(),num-cols)==k).map(x=>body-of(x.last()))
        let own=heads.at(k,default:[])
        calc.max(..(values+(body-of(own),)).map(x=>measure(x).width))+10pt
      })
      let n=f.caption.counter.at(f.location()).first()
      let fig-num=numbering(f.numbering,n)
      let cap=block(width:w,above:0pt,below:0pt,align(center,[#f.supplement #fig-num #if en{[(continued)]}else{[（續）]}]))
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)}else{.5pt})
      show table.cell:c=>context{
        let cont=c.y==0 and here().page()>f.location().page()
        let gap=if cont{measure(cap,width:width).height+6pt}else{0pt}
        block(above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            let delta=calc.max(0pt,(col-widths.first() - measure(c.body).width)/2 - 4.5pt)
            if cont{place(top+left,dx:-delta,pdf.artifact(cap))}
            place(top+left,dx:-delta,dy:gap,line(length:w,stroke:.7pt))
          }
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
      [#metadata(f.location()) <ntut-table-end>]
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead+20.7pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:20pt,weight:"bold")
  show heading.where(level:2):set text(size:18pt,weight:"bold")
  show heading.where(level:3):set text(size:16pt,weight:"bold")
  show heading.where(level:4):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(left)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+20.7pt,sticky:true)
  show heading.where(level:2):set block(above:lead+20.7pt,below:lead,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #n.first()]}else{[第#numbering("一",n.first())章]}}
    else{numbering("1.1",..n)}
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
        v(20.7pt)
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
    show heading.where(level:1):set text(size:12pt,weight:"bold")
    show heading.where(level:1):set align(left)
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
  if has(s("symbols")){
    next()
    title-heading(if en{[List of Symbols]}else{zh([符號彙編])},listed:true)
    s("symbols")
  }
  if has(s("formulas")){
    next()
    title-heading(if en{[List of Formulas]}else{zh([公式彙編])},listed:true)
    s("formulas")
  }
  if named and has(s("vita")){
    next()
    title-heading(if en{[Author Introduction]}else{zh([作者簡介])},listed:true)
    s("vita")
  }
  if printing{
    next()
    set page(numbering:none,footer:none,background:none)
    blank()
    v(1pt)
  }
}
