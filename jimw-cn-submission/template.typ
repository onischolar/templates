#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let face=zh-serif
  let serif=latin-serif
  let hei=latin-sans.slice(0,-2)+zh-sans
  let kai=zh-kai
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if k=="affiliation_en" and u.at("name_en",default:"")!=""{u.name_en}else{u.name})
  let uni=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let middle(c,font:face,fs:9pt,weight:"regular",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let men(en:false)={
    let nkey=if en{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(nkey,default:"")!="")
    if valid.len()>0{
      let fn=if en{serif}else{zh-fangsong}
      middle(valid.map(a=>{
        let ns=units(a,"affiliation").dedup().map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if uni.len()>1 and ns.len()>0{super(ns.join(","))}]
      }).join(if en{", "}else{"，"}),font:fn,fs:if en{10.5pt}else{14pt},lead:6.15pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#if uni.len()>1{[#(i + 1)#if en{[. ]}else{[．]}]}#e]}
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle([#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}],
        font:if en{serif}else{kai},fs:if en{9pt}else{10.5pt},lead:5.65pt)}
    }
  }
  let paper-note()={
    let first=people.at(0,default:none)
    let corr=people.find(a=>a.at("corresponding",default:false))
    let bio1=p("first_author_bio")
    let bio2=p("corresponding_bio")
    set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    if first!=none and (bio1!="" or bio2!=""){
      line(length:36pt,stroke:.5pt)
      if bio1!=""{
        [#if corr==first and (bio2=="" or bio2==bio1){[第一作者兼通信作者]}else{[第一作者]}：#first.name，#bio1];parbreak()
      }
      if corr!=none and bio2!="" and (corr!=first or bio2!=bio1){
        [#if corr==first and bio1==""{[第一作者兼通信作者]}else{[通信作者]}：#corr.name，#bio2]
      }
    }
  }
  let note-h=measure(block(width:160mm,paper-note())).height
  let fronttext(c,en:false)=block(width:100%,breakable:true,below:6pt,{
    set text(font:if en{serif}else{face},size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    c
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:23mm,bottom:23mm),
    header:none,footer:none,numbering:none)
  set text(font:face,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let numbers=counter(heading).at(it.location())
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..numbers)#h(.6em)]}else{[]}
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    block(width:100%,sticky:true,above:8pt,below:5pt,
      text([#prefix#it.body],font:if it.level<=2{hei}else{face},weight:"bold",size:if it.level==1{13pt}else{11pt}))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:serif,size:9pt,weight:"bold")[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{

      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context if f.caption!=none and here().page()>f.location().page(){
          middle([表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body],font:hei);v(5pt,weak:false)
        })
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Tab. #f.caption.counter.display(f.caption.numbering) #it.body],font:serif,weight:"bold",lead:5pt)
          }
          parts.last()
        })}else{table.cell(colspan:hd.children.len(),inset:0pt,[])}
        context {
          let minimum=if f.caption!=none{calc.min(128pt,measure(text(font:hei,size:9pt,[表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body])).width + 4pt)}else{0pt}
          let natural=measure(t).width
          let cols=if minimum > 0pt and natural < minimum { (minimum/hd.children.len(),)*hd.children.len() } else { t.columns }
          table(columns:cols,table.header(trans,cont,table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
        }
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
  if note-h>0pt{
    place(bottom,scope:"parent",float:true,clearance:7pt,block(width:100%,paper-note()))
  }
  middle(meta.title,font:hei,fs:20pt,weight:"bold",lead:8pt)
  if people.len()>0{v(6pt);men()}
  if s("abstract")!=[]{v(7pt);fronttext([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{fronttext([#strong[关键词：]#meta.keywords_list.join("；")])}
  if g("clc")!=""{fronttext([#strong[中图分类号：]#g("clc")])}
  if g("title_en")!=""{v(7pt);middle(g("title_en"),font:serif,fs:16pt,weight:"bold",lead:6pt)}
  if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);men(en:true)}
  if s("abstract-en")!=[]{v(6pt);fronttext([#strong[Abstract: ]#s("abstract-en")],en:true)}
  if meta.keywords_en_list.len()>0{fronttext([#strong[Key words: ]#meta.keywords_en_list.join("; ")],en:true)}
  slots.body
  if not blind and s("acknowledgements")!=[]{middle([致谢],font:hei,fs:14pt,weight:"bold");s("acknowledgements")}
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    heading([参考文献],numbering:none)
    { set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt);set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:5pt,spacing:5pt,justify:false);slots.at("bib_manual",default:none) }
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
    let first-material=items.position(material)
    let splits=items.enumerate().filter(((i,h))=>first-material!=none and i>first-material and is-top(h)).map(q=>q.first())+(items.len(),)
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
}
