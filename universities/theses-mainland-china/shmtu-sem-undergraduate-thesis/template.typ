#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind",default:false)==true
  let people=if blind{()}else{m("authors",default:()).map(x=>x.at("name",default:"")).filter(has)}
  let name=if people.len() > 0{people.join("、")}else{""}
  let title=m("title")
  let full-title=if has(m("subtitle")){[#title#linebreak()——#m("subtitle")]}else{title}
  let face=latin-serif+zh-serif
  let tx(x,z:12pt,f:face,b:false)=text(x,size:z,font:f,weight:if b{"bold"}else{"regular"})
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let flush(x)=align(right,plain(x))
  let br()=pagebreak(weak:true)
  let tag(v,l)=[#metadata(v)#l]
  let main=<shmtu-body>
  let fm=<shmtu-preface>
  let hd=<shmtu-heading>
  let nt=<shmtu-note>
  let endmatter=<shmtu-after-folio>
  let app=<shmtu-appendix-start>
  let margins=(top:25.4mm,bottom:25.4mm,left:41.7mm,right:21.7mm)
  set document(title:title,author:people)
  set text(size:12pt,font:face,lang:"zh",top-edge:.88em,bottom-edge:-.12em)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:10pt,spacing:10pt)
  set page(paper:"a4",margin:margins)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(top:58pt,bottom:76pt,left:70.9pt,right:79.4pt))[
      #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      #context {
        let fields=(( [论文题目：],full-title),([姓　　名：],name),([学　　院：],m("college",default:"经济管理学院")),([专　　业：],m("major")),([班　　级：],m("cohort")),([指导教师：],m("supervisor")),([完成时间：],if has(m("completion_date")){m("completion_date")}else{[　　年　　月]}))
        let details(gap:14pt)=pad(left:75.5pt,right:43pt,{
          for (l,vv) in fields {
            let long=measure(tx(vv,z:16pt),width:161pt).height > 37pt
            grid(columns:(90pt,1fr),align:left+top,tx(l,z:16pt),block(width:if l==[论文题目：] or long{100%}else{161pt},inset:(bottom:1.3pt),stroke:(bottom:.6pt),tx(vv,z:16pt)))
            v(gap)
          }
        })
        let excess=calc.max(0pt,measure(details(),width:445pt).height - 290pt)
        flush(tx([学号：#m("student_id")],z:16pt))
        v(calc.max(20pt,64pt - excess*.55))
        mid(image("cover-wordmark.png",alt:"上海海事大学校名",width:252pt))
        v(9pt)
        mid(tx([本科毕业论文（设计）],z:36pt,b:true))
        v(calc.max(18pt,54pt - excess*.45))
        mid(image("cover-crest.png",alt:"上海海事大学校徽",width:105.72pt))
        v(1fr)
        details(gap:calc.max(8pt,14pt - calc.max(0pt,excess - 50pt)/7))
      }
    ]
  }
  let folio(loc)={
    let p=loc.page()
    let n=query(main).first().location().page()
    let f=query(fm).first().location().page()
    if p >= n{str(p - n + 1)}else{numbering("I",p - f + 1)}
  }
  let active(p)={let fin=query(endmatter).at(0,default:none);fin==none or p < fin.location().page()}
  set page(header-ascent:0pt,footer-descent:0pt,
    header:context{
      let p=here().page()
      if p >= query(main).first().location().page() and active(p){
        place(top,dy:41pt,block(width:100%,inset:(bottom:3pt),stroke:(bottom:.55pt),mid(tx(title,z:10.5pt))))
      }
    },
    footer:context{if here().page() >= query(fm).first().location().page() and active(here().page()){place(bottom,dy:-39pt,block(width:100%,mid(tx(folio(here()),f:latin-serif))))}}
  )
  let phase(l,sz:18pt,f:zh-sans,gap:22pt,b:true)=block(width:100%,sticky:true,above:0pt,below:gap,mid(tx(l,z:sz,f:f,b:b)))
  if not blind{
    {
      set text(size:14pt,font:face)
      set par(first-line-indent:(amount:28pt,all:true),leading:17.2pt,spacing:17.2pt)
      let line(w)=box(width:w,stroke:(bottom:.5pt),height:10pt)
      let sig(l,w)= [#l#line(w)]
      let items=pad(left:-47.3pt,right:10pt)[
        #v(13.2pt)
        #phase([论文独创性声明],sz:16pt,f:face,gap:47.5pt,b:false)
        本论文是我个人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人或者其他机构已经发表或撰写过的研究成果。其他同志对本研究的启发和所做的贡献均已在论文中作了明确的声明并表示了感谢。
        #flush([#sig([作者签名：],70pt)#h(9pt)#sig([日期：],70pt)])
        #v(94pt)
        #phase([论文版权使用授权书],sz:16pt,f:face,gap:47.5pt,b:false)
        本论文作者完全了解学校有关保留、使用论文的规定，即：学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权上海海事大学可以将本论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本论文。

        本论文属于（请在以下相应方框内打“√”）：

        □ 保密，在 #h(30pt) 年解密后适用本使用授权书。

        □ 不保密。
        #flush([#sig([作者签名：],60pt)#h(6pt)#sig([导师签名：],60pt)#h(6pt)#sig([日期：],60pt)])
      ]
      items
    }
    br()
  }
  tag(none,fm)
  let abs(k,l,p,key,eng:false)={
    if has(s(k)){
      phase(l,f:if eng{latin-serif}else{zh-sans})
      if eng{set text(font:latin-serif);s(k)}else{s(k)}
      if has(m(key)){
        v(12pt)
        let fs=if eng{latin-serif}else{face}
        let w=str(m(key)).replace(regex("[，,；;]\\s*"),if eng{"; "}else{"；"}).trim("；; ")
        plain([#tx(p,f:fs,b:true)#tx(w,f:fs)])
      }
    }
  }
  if has(s("abstract")) or has(s("abstract-en")){
    abs("abstract",[摘　要],[关键词：],"keywords")
    if has(s("abstract")) and has(s("abstract-en")){v(35pt)}
    abs("abstract-en",[Abstract],[Key words: ],"keywords_en",eng:true)
    br()
  }
  let zh=m("heading_scheme",default:"decimal")=="chinese"
  let hnum(..raw)={
    let a=raw.pos()
    if not zh{(if a.len() > 1 and a.first()==0{a.slice(1)}else{a}).map(str).join(".")}
    else if a.len()==1{numbering("一",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  }
  let intro-name=it=>it.level==1 and it.body in ([绪论],[引言],[前言],[结论])
  let pre(it)=if it.numbering==none or intro-name(it){[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(1em)}
  phase([目　录])
  {
    show outline.entry:it=>context{
      let e=it.element;let l=e.location()
      let a=query(hd).find(x=>x.value==l)
      let loc=if a==none{l}else{a.location()}
      block(width:100%,above:0pt,below:8.56pt,plain(link(loc,[
        #h((e.level - 1)*12pt)#pre(e)#e.body#h(.42em)#box(width:1fr,repeat([.],gap:1.2pt))#h(.42em)#folio(loc)
      ])))
    }
    outline(title:none,depth:3)
  }
  br()
  tag(none,main)
  let chapter=counter("shmtu-chapter")
  let item-id(c,i)=if c==0{numbering("1",i)}else{numbering("1.1",c,i)}
  let item=i=>context item-id(chapter.get().first(),i)
  let fig-count=counter(figure.where(kind:image))
  let tab-count=counter(figure.where(kind:table))
  let eq-count=counter(math.equation)
  set heading(numbering:hnum)
  show heading.where(level:1):it=>{
    let special=intro-name(it)
    let numbered=it.numbering!=none and not special
    context{
      let anchor=query(main).first().location()
      let appendix=query(app).at(0,default:none)
      if (appendix==none or here().page() < appendix.location().page()) and (it.location().page() > anchor.page() or here().position().y > 110pt){br()}
    }
    if numbered{
      chapter.step()
      fig-count.update(0)
      tab-count.update(0)
      eq-count.update(0)
    }
    phase([#tag(it.location(),hd)#if numbered{pre(it)}#it.body],sz:if it.numbering==none{18pt}else{16pt})
    if special and it.numbering!=none{counter(heading).update((..n)=>(calc.max(0,n.pos().first() - 1),))}
  }
  show heading.where(level:2):it=>block(width:100%,sticky:true,above:22pt,below:22pt,plain(tx([#tag(it.location(),hd)#pre(it)#it.body],z:14pt,f:zh-sans)))
  show heading.where(level:3):it=>block(width:100%,sticky:true,above:22pt,below:22pt,plain(tx([#tag(it.location(),hd)#pre(it)#it.body],f:zh-sans)))
  show heading.where(level:4):it=>block(width:100%,sticky:true,above:10pt,below:10pt,plain(tx([#pre(it)#it.body])))
  let c-note=counter("shmtu-note")
  let end-id(n)=label("shmtu-note-"+str(n))
  set footnote.entry(separator:none,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>{
    c-note.step()
    context{
      let n=c-note.get().first()
      tag((num:n,body:it.body),nt)
      super(link(end-id(n),numbering("①",n)))
    }
  }
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:item)
  show figure.where(kind:table):set figure(supplement:[表],numbering:item)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(font:face,size:12pt)
  set table(stroke:(x,y)=>(top:if y==0{1pt}else{none},bottom:if y==0{.55pt}else{none}),align:center+horizon)
  show table:it=>block(breakable:true,stroke:(bottom:1pt),it)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:i=>context [（#item(i)）],number-align:right+horizon)
  show ref:r=>{
    let e=r.element
    if r.form=="normal" and e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let l=e.location()
      let c=counter(figure.where(kind:e.kind)).at(l).first()
      let marker=query(app).at(0,default:none)
      let number=if marker!=none and l.page()>=marker.location().page(){numbering("A1",counter(heading).at(l).first(),c)}else{item-id(chapter.at(l).first(),c)}
      let lead=if r.supplement==auto{e.supplement}else{r.supplement}
      link(l,if lead==none or lead==[]{number}else{[#lead#sym.space.nobreak#number]})
    }else if r.form=="normal" and e!=none and e.func()==math.equation and e.block and e.numbering!=none{
      let l=e.location()
      let marker=query(app).at(0,default:none)
      let number=if marker!=none and l.page()>=marker.location().page(){numbering("A1",counter(heading).at(l).first(),eq-count.at(l).first())}else{item-id(chapter.at(l).first(),eq-count.at(l).first())}
      let lead=if r.supplement==auto{[式]}else{r.supplement}
      link(l,if lead==none or lead==[]{[（#number）]}else{[#lead#sym.space.nobreak（#number）]})
    }else{r}
  }
  s("body")
  if has(s("bibliography")){
    br();heading(numbering:none,[参考文献]);plain(render-bib(s("bibliography"),size:12pt))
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
  if has(s("appendix")){br();tag(none,app);render-appendix(s("appendix"), bare:{heading(numbering:none,[附录])})}
  context{
    let rows=query(nt)
    if rows.len() > 0{
      br();tag(none,endmatter);phase([注释])
      for e in rows{
        let n=e.value.num
        block(width:100%,breakable:true,above:0pt,below:8pt,plain(tx([
          #tag(n,end-id(n))#link(e.location(),numbering("①",n))#h(5pt)
          #{show footnote:it=>it.body;e.value.body}
        ],z:10.5pt)))
      }
    }
  }
  if not blind and has(s("acknowledgements")){
    br();tag(none,endmatter);heading(numbering:none,outlined:false,[谢　辞]);s("acknowledgements")
  }
}
