#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let doctor=g("degree-type",d:"master")=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"Doctoral Dissertation"}else{"Master’s Dissertation"}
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
  let fs=14pt
  let lead=10.15pt
  let single=2pt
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
  set par(leading:lead,spacing:lead + 12pt,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let date=g("publication-date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中 華 民 國 #str(int(dates.first()) - 1911).clusters().map(x=>"〇一二三四五六七八九".clusters().at(int(x))).join() 年 #numbering("一",int(dates.last())) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  set page(paper:"a4",margin:(top:30mm,bottom:35mm,left:35mm,right:30mm),numbering:none)
  let cl(c,size:20pt)=center-line(c,size:size,line-lead:7pt)
  zh(cl([國立高雄師範大學工業科技教育學系]),kind:"emph")
  zh(cl(zh-degree),kind:"emph")
  v(1.25fr)
  zh(cl(zh-title),kind:"emph")
  if en{cl(en-title)}
  v(2fr)
  if named{
    align(center,block(width:75%,text(size:20pt,grid(columns:(auto,auto),column-gutter:5pt,row-gutter:8pt,align:(right+top,left+top),
      zh([指導教授：],kind:"emph"),zh([#zh-advisor],kind:"emph"),
      zh([研 究 生：],kind:"emph"),zh([#zh-name 撰],kind:"emph")))))
  }
  v(1.5fr)
  zh(cl(roc),kind:"emph")
  next()
  if named and has(s("approval")){s("approval");next()}
  set page(margin:(top:25mm,bottom:25mm,inside:32mm,outside:25mm),numbering:"i",number-align:center,footer-descent:8mm)
  counter(page).update(1)
  let title-heading(c,listed:true)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    title-heading(zh([誌　謝],kind:"emph"),listed:false)
    s("acknowledgements")
    next()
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
      center-line(zh-title,size:16pt,bold:true)
      if named{center-line([指導教授：#zh-advisor]);center-line([研 究 生：#zh-name])}
      v(lead);title-heading(zh([中文摘要],kind:"emph"),listed:false)
      zabs
      parbreak()
      let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
      if has(kw){clean([關鍵字：#kw])}
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      center-line(en-title,size:16pt,bold:true)
      if named{center-line([Adviser: #en-advisor]);center-line([Author: #en-name])}
      v(lead);title-heading([ABSTRACT],listed:false)
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([Keywords: #keys.join(", ")])}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目　錄],kind:"emph")},listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if e.body()==[Abstract]{if en{[English Abstract]}else{zh([英文摘要])}}else if e.body()==zh([摘　要],kind:"emph"){if en{[Chinese Abstract]}else{zh([中文摘要])}}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let listing(c,target)=context if query(target).len()>0{
    title-heading(c,listed:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,target:target)
    next()
  }
  listing(if en{[List of Tables]}else{zh([表　次],kind:"emph")},figure.where(kind:table,outlined:true))
  listing(if en{[List of Figures]}else{zh([圖　次],kind:"emph")},figure.where(kind:image,outlined:true))
  set page(numbering:"1",footer:context{
    let p=here().page()
    let ends=query(<nknu-table-end>)
    if ends.any(m=>m.value.page()<=p and p < m.location().page()){
      place(top+right,dy:-6pt,text(size:10pt,if en{[(continued on next page)]}else{[（續）]}))
    }
    align(center,text(font:latin-serif,counter(page).display("1")))
  })
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:if en{[. ]}else{[ ]})
  show figure.where(kind:image):set figure.caption(position:top,separator:[ ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    context [#c.supplement #c.counter.display(c.numbering)]
    linebreak()
    strong(c.body)
  }))
  show figure:set block(above:lead,below:lead)
  show figure:set align(left)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let head=t.fields().at("children",default:()).first(default:none)
    let w=calc.min(153mm,measure(t,width:153mm).width)
    if f.caption==none or head==none or head.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let width=153mm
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
      let cap=block(width:153mm,above:0pt,below:0pt,align(left,text(size:12pt,[#f.supplement #fig-num #linebreak() #strong(f.caption.body) #if en{[(continued)]}else{[（續）]}])))
      let last-row=calc.ceil(rows.len()/num-cols)
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)}else if y==last-row{(bottom:.7pt)}else{none})
      show table.cell:c=>context{
        let cont=c.y==0 and here().page()>f.location().page()
        let gap=if cont{measure(cap,width:width).height+6pt}else{0pt}
        block(above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            let delta=5pt
            if cont{place(top+left,dx:-delta,pdf.artifact(cap))}
            place(top+left,dx:-delta,dy:gap,line(length:w,stroke:.7pt))
          }
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
      [#metadata(f.location()) <nknu-table-end>]
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:18pt,weight:"bold")
  show heading.where(level:2):set text(size:16pt,weight:"bold")
  show heading.where(level:3):set text(size:14pt,weight:"bold")
  show heading.where(level:4):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(center)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead,below:lead,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if en{numbering(("I.","A.","(A)","1.","(1)","a.").at(calc.min(n.len(),6)-1),n.last())}
    else if n.len()==1{[第#numbering("一",n.last())章]}
    else if n.len()==2{[第#numbering("一",n.last())節]}
    else{numbering(("壹、","一、","（一）","1.").at(calc.min(n.len()-3,3)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}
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
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if has(manual) or entries.len()>0{
    next()
    title-heading(if en{[References]}else{zh([參考文獻])})
    if has(manual){clean(manual)}
    for (flag,title) in ((true,if en{[Chinese Sources]}else{[一、中文部分]}),(false,if en{[English Sources]}else{[二、外文部分]})){
      let refs=entries.filter(e=>e.lang.starts-with("zh")==flag)
      if refs.len()>0{
        block(width:100%,sticky:true,above:lead,below:lead,text(size:14pt,weight:"bold",title))
        oni-bib-default(mode:"hanging",entries:refs,leading:lead,entry-spacing:lead,hanging-indent:2em)
      }
    }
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
}
