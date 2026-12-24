#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind;let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[]);let g(k)=meta.at(k,default:"");let p(k)=if blind{""}else{g(k)}
  let face=zh-serif;let serif=latin-serif;let hei=latin-sans.slice(0,-2)+zh-sans;let kai=zh-kai
  let wide=170mm;let units(a,k)=a.at("affiliation_list",default:()).map(u=>if k=="affiliation_en"{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}else{u.name})
  let uni=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let middle(c,font:face,fs:9pt,weight:"regular",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let men(en:false)={
    let nkey=if en{"name_en"}else{"name"};let valid=people.filter(a=>a.at(nkey,default:"")!="")
    if valid.len()>0{
      let fn=if en{serif}else{kai}
      middle(valid.map(a=>{
        let ns=units(a,"affiliation").dedup().map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if uni.len()>1 and ns.len()>0{super(ns.join(","))}]
      }).join(if en{", "}else{"，"}),font:fn,fs:12pt,lead:4.1pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#if uni.len()>1{[#(i + 1)#if en{[. ]}else{[．]}]}#e]}
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle([#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}],
        font:if en{serif}else{kai},fs:9pt,lead:7.1pt)}
    }
  }
  let header=context{
    let n=here().page()
    let vnum=if g("volume")!=""{[第#g("volume") 卷]}else{[]}
    let inum=if g("issue")!=""{[第#g("issue") 期]}else{[]}
    let head=[智 能 系 统 学 报]
    let short=if g("short_title")!=""{g("short_title")}else{meta.title}
    let display=if short.clusters().len()>29{short.clusters().slice(0,28).join("")+"…"}else{short}
    let author=if people.len()>0{people.first().name+if people.len()>1{"，等："}else{"："}}else{""}
    let f=[·#(n)·]
    set text(font:face,size:9pt)
    if n==1{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),[#vnum #inum],head,[])
      align(center,text("CAAI Transactions on Intelligent Systems",font:serif,size:8pt))
    }else if calc.even(n){
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),f,head,vnum)
    }else{grid(columns:(1fr,10fr,1fr),align:(left,center,right),inum,[#author#display],f)}
    line(length:100%,stroke:.6pt)
  }
  let foot()={
    set text(font:face,size:7.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    if g("received")!="" or g("revised")!=""{[#if g("received")!=""{[到稿日期：#g("received")]}#h(1em)#if g("revised")!=""{[返修日期：#g("revised")]}];parbreak()}
    if p("funding")!=""{[基金项目：#p("funding")];parbreak()}
    if p("corresponding_note")!=""{[通信作者：#p("corresponding_note")]}
  }
  let paragraph(c,en:false,ins:6pt,space:6pt)=block(width:100%,breakable:true,below:space,{
    set text(font:if en{serif}else{face},size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ins,all:true),leading:5pt,spacing:5pt,justify:true)
    c
  })
  let front()={
    middle(meta.title,font:hei,fs:18pt,weight:"bold",lead:9pt)
    if people.len()>0{v(6pt);men()}
    if s("abstract")!=[]{v(9pt);paragraph([#strong[摘 要　]#s("abstract")],ins:0pt)}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")],ins:0pt)}
    let codes=(("clc","中图分类号："),("doc_code","文献标志码："),("article_no","文章编号：")).filter(((k,t))=>g(k)!="")
    if codes.len()>0{paragraph(codes.map(((k,t))=>[#strong(t)#g(k)]).join(h(1em)),ins:0pt)}
    if p("cite_cn")!=""{paragraph([#strong[中文引用格式：]#p("cite_cn")],ins:0pt)}
    if p("cite_en")!=""{paragraph([#strong[英文引用格式：]#p("cite_en")],en:true,ins:0pt)}

    if g("title_en")!=""{v(7pt);middle(g("title_en"),font:serif,fs:15pt,weight:"bold",lead:6pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);men(en:true)}
    if s("abstract-en")!=[]{v(6pt);paragraph([#strong[Abstract　]#s("abstract-en")],en:true,ins:0pt)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Keywords　]#meta.keywords_en_list.join(", ")],en:true,ins:0pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:56.7pt,right:56.7pt,top:70.9pt,bottom:45.35pt),header:header,header-ascent:22.7pt,numbering:none)
  set columns(gutter:21.2pt)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.6pt,spacing:5.6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let d=it.level
    let f=if d==1{zh-fangsong}else if d==2{hei}else{kai}
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.65em)]}else{[]}
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
    block(width:100%,sticky:true,above:if d==1{6pt}else{0pt},below:if d==1{6pt}else{0pt},
      text([#prefix#it.body],size:if d==1{14pt}else{10.5pt},font:f,weight:if d <=2{"bold"}else{"regular"}))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:serif,size:9pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show figure.where(kind:table):f=>context{
    let idx=query(figure.where(kind:table)).position(g=>g.location()==f.location())
    let mark=label("oni-table-first-"+str(if idx==none{0}else{idx}))
    let first-page()={let a=query(mark).at(0,default:none);if a==none{f.location().page()}else{a.location().page()}}
    show figure.caption:cap=>[#metadata(none)#mark#cap]
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{

      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context if f.caption!=none and here().page()>first-page(){block(width:100%,inset:(bottom:5pt),{
          middle([表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body],font:hei)
        })})
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()==first-page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Tab. #f.caption.counter.display(f.caption.numbering) #it.body],font:serif,fs:9pt,lead:5pt)
          }
          parts.last()
        })}else{table.cell(colspan:hd.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,cont,table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show footnote.entry:set text(size:7.5pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let theorem=(Theorem:"定理",Definition:"定义",Lemma:"引理",Proof:"证明",Proposition:"命题",Corollary:"推论",Algorithm:"算法")
  show figure.where(kind:"theorem").or(figure.where(kind:"definition"),figure.where(kind:"lemma"),figure.where(kind:"proof"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"algorithm")):it=>{
    show regex("^(Theorem|Definition|Lemma|Proof|Proposition|Corollary|Algorithm)"):t=>text(theorem.at(t.text),font:hei,weight:"bold")
    it
  }
  if g("innovation")!=""{
    set page(columns:1,margin:(left:51.05pt,right:51.05pt,top:70.9pt,bottom:45.35pt))
    set text(font:face,size:10.5pt)
    table(columns:(16pt,1fr),inset:6pt,stroke:.6pt,align:(center+horizon,left+top),
      [文 #linebreak() 章 #linebreak() 题 #linebreak() 目],meta.title,
      [创 #linebreak() 新 #linebreak() 点 #linebreak() 自 #linebreak() 述],block(width:100%,g("innovation")))
    if g("doi")!=""{text([DOI: #g("doi")],size:9pt,font:serif)}
    pagebreak()
  }
  if measure(front(),width:wide).height < 510pt{
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
  }else{set page(columns:1);front()}
  if g("received")!="" or g("revised")!="" or p("funding")!="" or p("corresponding_note")!=""{
    box(width:0pt,hide(footnote(numbering:_=>[],foot())))
  }
  show heading.where(level:1):it=>if it.body==[绪论] or it.body==[引言]{counter(heading).update(0)}else{it}
  slots.body
  if not blind and s("acknowledgements")!=[]{middle([致谢],font:hei,fs:14pt,weight:"bold");s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]){
    heading([参考文献],numbering:none)
    {set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt);set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:5pt,spacing:5pt,justify:false);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:5pt,{
        set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if s("appendix")!=[]{
    let items=s("appendix").at("children",default:(s("appendix"),))
    let is-top(x)=x.func()==heading and x.depth==1
    let material(x)=repr(x)!="[]" and repr(x.func()) not in ("space","context","parbreak","linebreak")
    let first-material=items.position(material);let splits=items.enumerate().filter(((i,h))=>first-material!=none and i>first-material and is-top(h)).map(q=>q.first())+(items.len(),)
    counter(heading).update(0)
    set heading(numbering:"A.1")
    for (i,e) in splits.enumerate(){
      let first=if i==0{0}else{splits.at(i - 1)}
      let piece=items.slice(first,e)
      let letter=numbering("A",i + 1)
      let label(n)=[#letter#n]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:label)
      show figure.where(kind:table):set figure(numbering:label)
      set math.equation(numbering:n=>[(#label(n))])
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:6pt,below:6pt,
        text([附录 #letter #it.body],font:hei,size:12pt,weight:"bold"))
      if not piece.any(is-top){heading(numbering:none)[]}
      piece.join()
    }
  }
  if not blind{
    let bio(k,c)=if c!=[]{
      set text(font:face,size:9pt)
      if p(k)!=""{grid(columns:(22mm,1fr),column-gutter:5pt,image("/"+p(k),width:22mm,height:28mm,fit:"contain"),c)}
      else{c}
    }
    if s("biography")!=[] or p("bio_second")!="" or p("bio_third")!=""{heading([作者简介],numbering:none)}
    bio("portrait",s("biography"))
    if p("bio_second")!=""{bio("portrait_second",p("bio_second"))}
    if p("bio_third")!=""{bio("portrait_third",p("bio_third"))}
  }
}
