#import "/__oni__/bib.typ": oni-bib-default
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
  let wide=481.88pt
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let uni=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let middle(c,font:face,fs:9pt,weight:"regular",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let men(en:false)={
    let nkey=if en{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(nkey,default:"")!="")
    if valid.len()>0{
      let fn=if en{serif}else{kai}
      middle(valid.map(a=>{
        let ns=units(a,"affiliation").dedup().map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if ns.len()>0{super(ns.join(","))}]
      }).join(if en{", "}else{"，"}),font:fn,fs:if en{10.5pt}else{14pt},lead:4.1pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#if uni.len()>0{[#(i + 1)#if en{[. ]}else{[．]}]}#e]}
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle([#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}],
        font:if en{serif}else{face},fs:if en{9pt}else{9pt},lead:5.5pt)}
    }
  }
  let header=context{
    let n=here().page()
    if n==1{align(center,text("西 南 交 通 大 学 学 报",font:face,size:9pt));line(length:100%,stroke:.4pt)}
    else{align(right,text(str(n),font:face,size:7.5pt))}
  }
  let foot()={
    set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if g("received")!=""{[收稿日期：#g("received")];parbreak()}
    if p("funding")!=""{[基金项目：#p("funding")];parbreak()}
    if p("author_note")!=""{[第一作者：#p("author_note")];parbreak()}
    if p("corresponding_note")!=""{[通信作者：#p("corresponding_note")];parbreak()}
    if not blind and s("biography")!=[]{[作者简介：#s("biography")];parbreak()}
  }
  let paragraph(c,font:face,fs:9pt,lead:5pt)=block(width:100%,breakable:true,below:4pt,{
    set text(font:font,size:fs,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    c
  })
  let front()={
    v(14pt)
    middle(meta.title,font:hei,fs:22pt,weight:"bold",lead:8pt)
    if people.len()>0{v(6pt);men()}
    if s("abstract")!=[]{v(7pt);paragraph([#strong[摘 要：]#s("abstract")],font:face,fs:9pt,lead:5pt)}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")],font:face,fs:9pt,lead:5pt)}
    let tags=(("clc","中图分类号："),("doc_code","文献标志码：")).filter(((k,t))=>g(k)!="")
    if tags.len()>0{paragraph(tags.map(((k,t))=>[#strong(t)#g(k)]).join(h(1em)))}
    if g("title_en")!=""{v(6pt);middle(g("title_en"),font:serif,fs:16pt,weight:"bold",lead:5pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(4pt);men(en:true)}
    if s("abstract-en")!=[]{v(5pt);paragraph([#strong[Abstract: ]#s("abstract-en")],font:serif,fs:9pt,lead:5pt)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ") ],font:serif,fs:9pt,lead:5pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:56.7pt,right:56.7pt,top:72pt,bottom:72pt),header:header,header-ascent:22pt,numbering:none)
  set columns(gutter:16.7pt)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let d=it.level
    let f=if d <=2{hei}else if d==3{kai}else{face}
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.65em)]}else{[]}
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    block(width:100%,sticky:true,above:if d==1{6pt}else{0pt},below:if d==1{6pt}else{0pt},
      text([#prefix#it.body],size:if d==1{14pt}else{10.5pt},font:f,weight:if d <=2{"bold"}else{"regular"}))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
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
          block(width:100%,inset:(bottom:5pt),middle([表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body],font:hei))
        })
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()==f.location().page(){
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
  if measure(front(),width:wide).height < 495pt{
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
  }else{set page(columns:1);front()}
  if g("received")!="" or p("funding")!="" or p("author_note")!="" or p("corresponding_note")!="" or (not blind and s("biography")!=[]){
    box(width:0pt,hide(footnote(numbering:_=>[],foot())))
  }
  show heading.where(level:1):it=>if it.body in ([绪论],[引言],[Introduction]){counter(heading).update(0)}else{it}
  slots.body
  if not blind and s("acknowledgements")!=[]{middle([致谢],font:hei,fs:14pt,weight:"bold");s("acknowledgements")}
  if slots.bibliography not in (none,[],[ ]){
    heading([参考文献],numbering:none)
    {set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt);slots.at("bib_manual", default: none)}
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
    pagebreak(weak:true)
    heading([附加材料],numbering:none)
    set heading(numbering:"S1.1")
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("appendix")
  }
}
