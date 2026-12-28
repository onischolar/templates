#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let en=g("lang_code",d:"zh")=="en"
  let degree=g("degree-type",d:"master")
  let doctor=degree=="doctor"
  let zh-degree=if doctor{"博士論文"}else{"碩士論文"}
  let en-degree=if doctor{"DOCTOR OF PHILOSOPHY IN PUBLIC ADMINISTRATION AND POLICY"}else if degree=="executive"{"EXECUTIVE MASTER OF PUBLIC ADMINISTRATION AND POLICY"}else{"MASTER OF PUBLIC ADMINISTRATION AND POLICY"}
  let named=not meta.is_blind
  let primary=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let trans=if named{g("author-translation")}else{""}
  let zh-name=if en{trans}else{primary}
  let en-name=if en{primary}else{trans}
  let zh-advisor=if named{if en{g("advisor-translation")}else{g("advisor")}}else{""}
  let en-advisor=if named{if en{g("advisor")}else{g("advisor-translation")}}else{""}
  let zh-dept="公共行政暨政策學系"
  let en-dept="PUBLIC ADMINISTRATION AND POLICY"
  let zh-title=if en{if has(g("title-translation")){g("title-translation")}else{meta.title}}else{meta.title}
  let en-title=if en{meta.title}else{g("title-translation")}
  let majors=("公共行政","公共政策","政治經濟與政府")
  let major-en=("PUBLIC ADMINISTRATION","PUBLIC POLICY","POLITICAL ECONOMY AND GOVERNMENT")
  let major=if doctor{zh-dept}else{majors.at(int(g("major",d:"0")))}
  let major-trans=if doctor{en-dept}else{major-en.at(int(g("major",d:"0")))}
  let date=g("publication-date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dates.first()) - 1911) 年 #str(int(dates.last())) 月]}else{date}
  let western=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  let acad=if valid{int(dates.first()) - 1911 - (if int(dates.last()) < 8{1}else{0})}else{0}
  let term=if valid and int(dates.last())>=2 and int(dates.last()) < 8{2}else{1}
  let fs=12pt
  let lead=8.7pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let zh(c,kind:"serif")=oni-passage("zh-TW",c,kind:kind)
  let text-en(c)={set text(font:latin-serif,lang:"en");c}
  let center-line(c,size:12pt,bold:false)=block(width:100%,align(center,{
    set text(size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c
  }))
  let clean(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
  set document(title:meta.title,author:())
  set text(font:if en{latin-serif}else{zh-serif},size:fs,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let wm=if has(s("watermark")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    align(center+horizon,s("watermark"))
  }else{none}
  let marker=metadata("ntpu-blank")
  let phase=state("ntpu-phase",0)
  let blank-page()={
    let here-blank=query(metadata.where(value:"ntpu-blank")).any(m=>m.location().page()==here().page())
    let actual=query(heading.where(level:1)).any(h=>h.location().page()==here().page()) or query(metadata.where(value:"ntpu-body")).any(m=>m.location().page()==here().page())
    here-blank and not actual
  }
  let odd()={next();marker;pagebreak(to:"odd",weak:true)}
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:30mm,right:20mm),numbering:"i",background:context if not blank-page(){wm},footer:context{
    if phase.get()==1 and not blank-page(){align(center,counter(page).display("i"))}
    if phase.get()==2 and not blank-page(){align(center,counter(page).display("1"))}
  },footer-descent:7mm)
  zh(center-line([國立臺北大學#zh-dept],size:20pt,bold:true),kind:"emph")
  zh(center-line(zh-degree,size:20pt,bold:true),kind:"emph")
  if g("draft",d:"final")=="defense"{zh(center-line([（口試本）],size:16pt),kind:"emph")}
  v(.75fr)
  if named{zh(center-line([指導教授：#zh-advisor],size:18pt),kind:"emph")}
  v(1.5fr)
  zh(center-line(zh-title,size:22pt,bold:true),kind:"emph")
  v(1.7fr)
  if named{zh(center-line([研究生：#zh-name　撰],size:18pt),kind:"emph")}
  v(.6fr)
  zh(center-line(roc,size:18pt),kind:"emph")
  next()
  if named and has(s("approval")){s("approval");next()}
  phase.update(1)
  counter(page).update(1)
  let title-heading(c,listed:true,size:24pt)={
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:size,weight:"bold")
    show heading:set align(center)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  if named and has(s("acknowledgements")){
    title-heading(if en{[Acknowledgments]}else{zh([謝詞],kind:"emph")},listed:false)
    s("acknowledgements")
    next()
  }
  let pages()=context{
    let final=query(<ntpu-last>).first(default:none)
    if final!=none{counter(page).at(final.location()).first()}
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
      title-heading([國立臺北大學　#(if acad>0{str(acad)}else{""}) 學年度第 #term 學期　學位論文提要],listed:false,size:14pt)
      let field(c)={set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);c}
      let ab={
        field(grid(columns:(1fr,auto),align:left+top,column-gutter:5mm,[論文題目：#zh-title],[論文頁數：#pages()]))
        v(3mm)
        field(grid(columns:(1fr,1fr),align:left+top,column-gutter:4mm,[所組別：#major],[系(所)：#zh-dept]))
        if named{field([學號：#g("student-id")]);field(grid(columns:(1fr,1fr),align:left+top,column-gutter:4mm,[研究生：#zh-name],[指導教授：#zh-advisor]))}
        v(7mm)
        field([論文提要內容：])
        zabs
        parbreak()
        let kw=if en{g("keywords_zh",d:"")}else{meta.keywords_list.join("、")}
        if has(kw){field([關鍵詞：#kw])}
      }
      context block(width:100%,stroke:.6pt,inset:5pt,breakable:true,height:if measure(ab,width:150mm).height < 205mm{218mm}else{auto},ab)
    },kind:"emph")
    next()
  }
  let eabs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(eabs){
    text-en({
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
      title-heading([ABSTRACT],listed:false,size:12pt)
      center-line(upper(en-title),size:12pt)
      if named{center-line([by],size:12pt);center-line(upper(en-name),size:12pt)}
      v(4mm)
      center-line(western,size:12pt)
      v(5mm)
      if named{[ADVISOR(S): #upper(en-advisor)];linebreak()}
      [DEPARTMENT: #en-dept];linebreak()
      [MAJOR: #major-trans];linebreak()
      [DEGREE: #en-degree]
      parbreak()
      set par(leading:single,spacing:single,first-line-indent:(amount:2em,all:true),justify:true)
      eabs
      parbreak()
      let keys=if en{meta.keywords_list}else{meta.keywords_en_list}
      if keys.len()>0{clean([#strong[Keywords:] #keys.join(", ")])}
    })
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    title-heading(if en{[Table of Contents]}else{zh([目錄])},listed:false)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,
      link(e.element.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),
      column-gutter:5pt,[#h((e.level - 1)*1.5em)#e.prefix() #if not en and e.body()==[Abstract]{zh([英文摘要])}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
    next()
  }
  let one-list(c,target)=context if query(target).len()>0{
    show outline.entry:e=>block(width:100%,above:0pt,below:lead,link(e.element.location(),
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:5pt,
      [#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())))
    if c!=none{title-heading(c,listed:false)}
    outline(title:none,target:target)
  }
  context{
    let tables=figure.where(kind:table,outlined:true)
    let figures=figure.where(kind:image,outlined:true)
    let n=query(tables).len()+query(figures).len()
    if query(tables).len()>=5 and query(figures).len()>=5{
      if query(tables).len()>0{one-list(if en{[List of Tables]}else{[表目次]},tables);next()}
      if query(figures).len()>0{one-list(if en{[List of Figures]}else{[圖目次]},figures);next()}
    }else if n>0{
      title-heading(if en{[List of Tables and Figures]}else{[表圖目次]},listed:false)
      one-list(if en{[Tables]}else{[表]},tables)
      one-list(if en{[Figures]}else{[圖]},figures)
      next()
    }
  }
  odd()
  set page(margin:(top:30mm,bottom:30mm,inside:30mm,outside:20mm),numbering:"1")
  phase.update(2)
  metadata("ntpu-body")
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:lead)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    context strong([#c.supplement #c.counter.display(c.numbering)])
    linebreak()
    if en{emph(c.body)}else{c.body}
  }))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show quote.where(block:true):q=>block(inset:(x:3em),if en{q.body}else{zh(q.body,kind:"emph")})
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let head=t.fields().at("children",default:()).first(default:none)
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
      let cap=block(width:width,above:0pt,below:0pt,align(left,strong([#f.supplement #fig-num #if en{[(continued)]}else{[（續）]}])))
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
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:24pt,weight:"bold")
  show heading.where(level:2):set text(size:22pt,weight:"bold")
  show heading.where(level:3):set text(size:16pt,weight:"bold")
  show heading.where(level:4):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(center)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead,below:lead,sticky:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if en{numbering(("I.","A.","(A)","1.","(1)","a.","(a)").at(calc.min(n.len(),7)-1),n.last())}else if n.len()==1{[第#numbering("一",n.last())章　]}else if n.len()==2{[第#numbering("一",n.last())節　]}else{numbering(("壹、","一、","（一）","1.","(1)","a.","(a)").at(calc.min(n.len()-2,7)-1),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸")}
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
        if i>0{odd()}
        counter(math.equation).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        markers.join()
        hd
      }
      content.join()
    }
  }
  let entries=slots.at("bib_entries",default:())
  let manual=slots.at("bib_manual",default:none)
  if has(manual) or entries.len()>0{
    odd()
    title-heading(if en{[References]}else{zh([參考書目])})
    if has(manual){clean(manual)}
    for (flag,title) in ((true,if en{[Chinese Sources]}else{[壹、中文部分]}),(false,if en{[Western Sources]}else{[貳、西文部分]})){
      let refs=entries.filter(e=>e.lang.starts-with("zh")==flag)
      if refs.len()>0{
        block(width:100%,sticky:true,above:lead,below:lead,text(size:16pt,weight:"bold",title))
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
    show heading.where(level:1):hd=>{
      odd()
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
  if named{
    next()
    title-heading([著作權聲明],listed:false,size:16pt)
    clean({
      [論文題目：#zh-title];linebreak()
      [論文頁數：#pages() 頁];linebreak()
      [系所組別：#zh-dept　#major];linebreak()
      [研究生：#zh-name];linebreak()
      [指導教授：#zh-advisor];linebreak()
      [畢業年月：#roc];linebreak()
      [本論文著作權為#zh-name 所有，並受中華民國著作權法保護。]
    })
  }
  [#metadata("ntpu-last") <ntpu-last>]
}
