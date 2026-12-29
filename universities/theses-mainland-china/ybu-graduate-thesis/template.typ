#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let dr=g("doctoral")==true
  let d=if dr{"博士"}else{"硕士"}
  let field=g("degree_field")
  let people=if blind{()}else{meta.authors.map(a=>a.name)}
  let person=people.join("、")
  let title=meta.title
  let school=[延边大学]
  let face=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let paper=(paper:"a4",margin:(top:28mm,bottom:28mm,left:30.9mm,right:30.9mm))
  let front=(paper:"a4",margin:(top:28mm,bottom:28mm,left:25mm,right:20mm))
  let t(x,n:12pt,f:face,w:"regular")=text(x,font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  let c(x,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    t(x,n:n,f:f,w:w)
  })
  let bare(x)=page(..front,header:none,footer:none,numbering:none,x)
  let br()=pagebreak(weak:true)
  let fill(rows,f:zh-kai)=grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:12pt,
    ..rows.map(((l,x))=>(t(l,n:16pt),t(x,n:16pt,f:f))).flatten())
  show:oni-academic-defaults
  set document(title:title,author:people)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  let cover(named)=bare({
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    if named{grid(columns:(1fr,auto),align:(left+top,right+top),image("ybu-emblem.png",alt:"延边大学校徽",width:25mm),[
      学校代码：10184\
      分 类 号：#g("clc")
    ])}else{v(25mm)}
    v(8mm);c([#field #d 学位论文],n:16pt,w:"bold")
    v(1fr);c(title,n:22pt,w:"bold")
    if g("title_en")!=""{v(7mm);c(g("title_en"),n:15pt,w:"bold")}
    v(2fr)
    if named{c(person,n:16pt,f:zh-kai);v(8pt)}
    if g("major")!=""{c(g("major"),n:16pt,f:zh-kai);v(8pt)}
    if named{c(school,n:16pt,w:"bold")};v(5mm)
  })
  if blind{
    if g("blind_cover")!=""{oni-embed-pdf-pages(g("blind_cover"))}else{cover(false)}
  }else{
    cover(true)
    bare({
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      grid(columns:(1fr,1fr),row-gutter:7pt,
        [分类号　#g("clc")],[密　级　#g("classification")],[U D C　#g("udc")],[学　号　#g("student_id")])
      v(22mm);c([#school#d 学位论文],n:18pt)
      v(1fr);c(title,n:26pt)
      if g("subtitle")!=""{v(8mm);c(g("subtitle"),n:22pt)}
      v(2fr)
      align(center,block(width:138mm,fill((([研究生姓名],person),([培 养 单 位],g("unit")),([指导教师姓名、职称],g("advisor")),
        ([学 科 专 业],g("major")),([研 究 方 向],g("research")),([论文提交日期],g("submitted"))))))
      v(9mm)
    })
    if g("signed_papers")!=""{oni-embed-pdf-pages(g("signed_papers"),pages:(1,2))}
    else{
      bare({
        set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
        v(27mm);c([本论文已达到#field#d 学位论文要求],n:19pt,w:"bold")
        v(1fr)
        let committee=g("committee").split("\n").filter(x=>x!="")
        let names=range(calc.max(5,committee.len())).map(i=>committee.at(i,default:""))
        align(center,block(width:124mm,fill((([答辩委员会主席],[#g("chair")　　（印）]),)+names.map(x=> ([答辩委员会委员],[#x　　（印）])),f:face)))
        v(1fr);c(school,n:16pt,w:"bold");v(10pt);c(if g("defense")==""{[　　年　月　日]}else{g("defense")},n:16pt);v(17mm)
      })
      bare({
        v(15mm);c([学位论文独创性声明],n:16pt,f:hei,w:"bold");v(14pt)
        [本人郑重声明：所呈交的学位论文系本人在导师指导下独立完成的研究成果。尽我所知，除了文中特别加以标记和致谢的部分外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含本人为获得任何教育机构的学位或学历而使用过的材料。与我一同工作的同事对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
        parbreak()
        [本人如违反上述声明，愿意承担由此引发的一切责任和后果。]
        v(19pt);c([研究生签名：　　　　　　日期：　　　年　　月　　日])
        v(24mm);c([学位论文使用授权声明],n:16pt,f:hei,w:"bold");v(14pt)
        [本人在导师指导下所完成的学位论文，学校有权保存其电子和纸制文档，可以借阅或上网公布本学位论文的全部或部分内容，可以向有关部门或机构送交并授权其保存、借阅或上网公布本学位论文的全部或部分内容。对于保密论文，按保密的有关规定和程序处理。]
        parbreak()
        [本学位论文属于：]
        parbreak()
        [1. 保密 □，在　　年解密后适用于本声明；2. 不保密 □。]
        v(19pt);c([研究生签名：　　　　　导师签名：　　　　　日期：　　　年　　月　　日])
      })
    }
  }
  let hd(..ns)={let i=ns.pos();if i.len()==1{[第#numbering("一",i.first())章]}else{numbering("1.1",..i)}}
  let prefix(x)=if x.numbering==none{[]}else{context numbering(x.numbering,..counter(heading).at(x.location()))}
  let sec(x,entry:true,f:hei,source:none)={
    show heading:z=>block(sticky:true,width:100%,above:0pt,below:20pt,c(z.body,n:16pt,f:f,w:"bold"))
    keep-label(source,heading(x,numbering:none,outlined:entry))
  }
  let folio(form)=context{
    let tail=query(<ybu-front-last>).last().location().page()
    if form!="I" or here().page()<=tail{
      align(center,move(dx:if form=="I"{-2.5mm}else{0pt},t(counter(page).display(form),n:10.5pt,f:latin-serif)))
    }
  }
  let fi=figure.where(kind:image)
  let ta=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  let toc()=context{
    let start=query(<ybu-body>).first().location().page()
    for x in query(heading).filter(h=>h.outlined and h.level<=3){
      let l=x.location();let p=counter(page).at(l).first()
      let front-page=l.page() < start
      let en=x.body==[Abstract]
      block(width:100%,below:8pt,link(l,[
        #h((x.level - 1)*12pt)#t([#if x.numbering!=none{[#prefix(x)#h(.55em)]}#x.body],f:if x.level==1 and not en{hei}else{face},w:if x.level==1{"bold"}else{"regular"})
        #h(.4em)#box(width:1fr,repeat[.])#h(.4em)#t(if front-page{numbering("I",p)}else{[(#p)]},f:latin-serif)
      ]))
    }
  }
  let letter(n)=numbering("A",n)
  let f-num(sel,n)=context{
    let all=query(sel).filter(x=>x.numbering!=none).slice(0,n)
    let x=all.at(-1,default:none)
    if x==none{[ #n ]}else{
      let marks=query(<ybu-appendix>)
      let which(z)=marks.filter(m=>m.location().page()<=z.location().page()).len()
      let a=which(x)
      let k=all.filter(y=>which(y)==a).len()
      if a==0{[#k]}else{[#letter(a)#k]}
    }
  }
  let lists(sel)=context{
    for (i,x) in query(sel).filter(y=>y.numbering!=none).enumerate(){
      if x.caption==none{continue}
      let l=x.location();let p=counter(page).at(l).first()
      block(width:100%,below:7pt,link(l,[
        #x.supplement#h(.35em)#f-num(sel,i+1)#h(.45em)#x.caption.body
        #h(.45em)#box(width:1fr,repeat[.])#h(.45em)#p
      ]))
    }
  }
  set page(..front,header:none,footer:folio("I"),footer-descent:4mm,numbering:none)
  counter(page).update(1)
  if s("preface")!=[]{sec([前言]);s("preface");br()}
  if s("abstract")!=[]{
    sec([摘　要])
    {set text(tracking:-.32pt);set par(leading:7.5pt,spacing:7.5pt);s("abstract")}
    if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#t([关键词：],f:hei,w:"bold")#meta.keywords_list.join("；")]})};br()
  }
  if s("abstract-en")!=[]{
    sec([Abstract],f:latin-serif)
    {set text(font:latin-serif,lang:"en");set par(leading:7.5pt,spacing:7.5pt);s("abstract-en")}
    if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);text(font:latin-serif,[#strong[Keywords:] #meta.keywords_en_list.join("; ")])})};br()
  }
  sec([目　录],entry:false);toc()
  if g("lists")==true{
    let has(sel)=query(sel).any(x=>x.caption!=none)
    if has(fi){br();sec([插图清单]);lists(fi)}
    if has(ta){br();sec([附表清单]);lists(ta)}
  }
  if s("symbols")!=[]{br();sec([符号及缩略语说明]);s("symbols")}
  [#metadata(none)<ybu-front-last>]
  if dr{pagebreak(to:"odd",weak:true)}else{br()}
  set page(..paper,header:none,footer:folio("1"),footer-descent:4mm,numbering:none)
  counter(page).update(1);[#metadata(none)<ybu-body>];counter(heading).update(0)
  set heading(numbering:hd)
  show heading:x=>{
    let i=calc.min(4,x.level)-1
    let gap=(21.5pt,12pt,6pt,6pt).at(i)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    block(width:100%,sticky:true,above:gap,below:gap,
      align(if i==0{center}else{left},t([#prefix(x)#h(.55em)#x.body],n:(16pt,15pt,14pt,12pt).at(i),f:hei,w:"bold")))
  }
  set math.equation(numbering:n=>[(#f-num(eq,n))],supplement:[式],number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>f-num(fi,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>f-num(ta,n))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set text(size:10.5pt)
  set table(align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let chunks(x)=x.at("children",default:(x,))
  let seen=false
  for x in chunks(s("body")){
    if x.func()==heading and x.depth==1{if seen{br()};seen=true}
    x
  }
  if slots.bib_entries.len()>0{
    br();sec([参考文献])
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    render-bib(slots.at("bib_manual", default: none),size:12pt,leading:7pt,entry-spacing:5pt)
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:5pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.55em,e.label,e.body)}
      })
    }
  }else if s("bibliography") not in (none,[],[ ]){
    br();sec([参考文献]);render-bib(s("bibliography"),size:12pt,leading:7pt,entry-spacing:5pt)
  }
  if not blind and s("acknowledgements")!=[]{br();sec([致谢]);s("acknowledgements")}
  if s("appendix")!=[]{
    let raw=chunks(s("appendix"))
    let k=raw.position(x=>x.func()==heading and x.depth==1)
    let ordered=if k==none{(heading(depth:1,[]),)+raw}else{
      let prefix=raw.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      anchor+(raw.at(k),)+prefix+raw.slice(k+1)
    }
    let a=0
    for x in ordered{
      if x.func()==heading and x.depth==1{
        a+=1;br();[#metadata(none)<ybu-appendix>];counter(heading).update((0,))
        let h=if x.body==[]{[附录 #letter(a)]}else{[附录 #letter(a)　#x.body]}
        sec(h,source:x)
      }else if x.func()==heading and a>0{
        let ai=a
        show heading:set heading(numbering:(..n)=>letter(ai)+"."+numbering("1.1",..n.pos().slice(1)))
        x
      }else{x}
    }
  }
  if not blind and g("binding_year")!=""{
    bare({
      let lines=(g("binding_year"),field+d+"学位论文",title,person)
      let rows=lines.map(x=>x.clusters())
      let size=calc.min(13pt,(225mm - 24pt)/rows.map(x=>x.len()).sum())
      align(center+horizon,stack(dir:ttb,spacing:8pt,..rows.map(r=>stack(dir:ttb,
        ..r.map(z=>align(center,t(z,n:size)))))))
    })
  }
}
