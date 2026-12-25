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
  let wide=146.5mm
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
      let fn=if en{serif}else{face}
      middle(valid.map(a=>{
        let ns=units(a,"affiliation").dedup().map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if uni.len()>1 and ns.len()>0{super(ns.join(","))}]
      }).join(if en{", "}else{"　"},last:if en{" and "}else{"　"}),font:fn,weight:if en{"regular"}else{"bold"},fs:10.5pt,lead:7.5pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#if uni.len()>1{[#(i + 1)#if en{[. ]}else{[．]}]}#e]}
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle([#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}],
        font:if en{serif}else{zh-fangsong},fs:9pt,lead:6pt)}
    }
  }
  let header=context if here().page()==1{
    align(right,text("http://www.jsjkx.com",font:serif,size:7.5pt))
    if g("doi")!=""{align(right,text([DOI: #g("doi")],font:serif,size:7.5pt))}
  }
  let foot()={
    set text(font:face,size:7.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    if g("received")!="" or g("revised")!=""{[#if g("received")!=""{[到稿日期：#g("received")]}#h(1em)#if g("revised")!=""{[返修日期：#g("revised")]}];parbreak()}
    if p("funding")!=""{[基金项目：#p("funding")];parbreak()}
    if p("funding_en")!=""{p("funding_en");parbreak()}
    if p("corresponding_note")!=""{[通信作者：#p("corresponding_note")]}
  }
  let paragraph(c,en:false,ins:6pt,space:6pt)=block(width:100%,breakable:true,below:space,{
    set text(font:if en{serif}else{face},size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ins,all:true),leading:5pt,spacing:5pt,justify:true)
    c
  })
  let front()={
    middle(meta.title,font:hei,fs:16pt,weight:"bold",lead:9pt)
    if people.len()>0{v(6pt);men()}
    if people.len()>0 and people.first().at("email",default:"")!=""{v(4pt);middle([( #people.first().email )],font:serif,fs:9pt)}
    if s("abstract")!=[]{v(9pt);paragraph([#strong[摘 要　]#s("abstract")],ins:0pt)}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")],ins:0pt)}
    if g("clc")!=""{paragraph([#strong[中图分类号　]#g("clc")],ins:0pt)}
    if g("title_en")!=""{v(7pt);middle(g("title_en"),font:serif,fs:14pt,weight:"bold",lead:6pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);men(en:true)}
    if s("abstract-en")!=[]{v(6pt);paragraph([#strong[Abstract　]#s("abstract-en")],en:true,ins:0pt)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Keywords　]#meta.keywords_en_list.join(", ")],en:true,ins:0pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header:header,header-ascent:28pt,numbering:none)
  set columns(gutter:35.4pt)
  set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:9pt,spacing:9pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let d=it.level
    let f=if d <=2{hei}else if d==3{kai}else{face}
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.65em)]}else{[]}
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
    block(width:100%,sticky:true,above:if d==1{6pt}else{0pt},below:if d==1{6pt}else{0pt},
      text([#prefix#it.body],size:if d==1{10.5pt}else{9pt},font:f,weight:if d <=2{"bold"}else{"regular"}))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:3pt)
  show figure.where(kind:table):set figure(gap:5.5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:serif,size:7.5pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show figure.where(kind:table):f=>{
    let token=("jsjkx-first-caption",f.location())
    show figure.caption.where(position:top):c=>{metadata(token);c}
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{

      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context {
          let first=query(metadata).find(x=>x.value==token)
          if f.caption!=none and first!=none and here().page()>first.location().page(){
          block(width:100%,inset:(bottom:5pt),middle([表 #numbering(f.caption.numbering,..f.caption.counter.at(f.location()))（续） #f.caption.body],font:hei))
          }
        })
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context {
          let first=query(metadata).find(x=>x.value==token)
          if first==none or here().page()==first.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Tab. #numbering(f.caption.numbering,..f.caption.counter.at(f.location())) #it.body],font:serif,fs:7.5pt,lead:5pt)
          }
          parts.last()
          }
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
  if measure(front(),width:wide).height < 510pt{
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
  }else{set page(columns:1);front()}
  if g("received")!="" or g("revised")!="" or p("funding")!="" or p("funding_en")!="" or p("corresponding_note")!=""{
    box(width:0pt,hide(footnote(numbering:_=>[],foot())))
  }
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
  if not blind{
    if s("biography")!=[]{heading([作者简介],numbering:none);s("biography")}
    let bio(k,v)=if p(v)!=""{
      set text(font:serif,size:9pt)
      if p(k)!=""{grid(columns:(22mm,1fr),column-gutter:5pt,image("/"+p(k),width:22mm,height:28mm,fit:"contain"),p(v))}
      else{p(v)}
    }
    bio("portrait","bio_en_first");bio("portrait_corresponding","bio_en_corresponding")
  }
}
