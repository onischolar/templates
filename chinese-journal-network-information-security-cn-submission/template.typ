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
  let wide=151mm
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation"{"name"}else{"name_en"},default:""))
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
      }).join(if en{", "}else{"，"}),font:fn,fs:10.5pt,lead:8pt)
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#if uni.len()>1{[#(i + 1)#if en{[. ]}else{[．]}]}#e]}
      }).filter(v=>v!=none)
      if lines.len()>0{v(5.65pt);middle([#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}],
        font:if en{serif}else{face},fs:9pt,lead:4pt)}
    }
  }
  let header=context{
    let n=here().page()
    let vol=if g("volume")!=""{[第#g("volume") 卷]}else{[]}
    let issue=if g("issue")!=""{[第#g("issue") 期]}else{[]}
    let journal=[网络与信息安全学报]
    let short=if g("short_title")!=""{g("short_title")}else{meta.title}
    let display=if short.clusters().len()>38{short.clusters().slice(0,37).join("")+"…"}else{short}
    let nm=if people.len()>0{people.first().name+if people.len()>1{"等: "}else{": "}}else{""}
    set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
    if n==1{
      let en-vol=if g("volume")!=""{[Vol. #g("volume")]}else{[]}
      let en-issue=if g("issue")!=""{[No. #g("issue")]}else{[]}
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),row-gutter:2pt,
       [#vol #issue],journal,[#en-vol #en-issue],
       g("pub_date_cn"),text("Chinese Journal of Network and Information Security",font:serif,size:8.5pt),g("pub_date_en"))
      v(2pt);line(length:100%,stroke:.6pt)
    }else{
      if calc.even(n){grid(columns:(1fr,2fr,1fr),align:(left,center,right),[·#(n)·],journal,vol)}
      else{grid(columns:(1fr,8fr,1fr),align:(left,center,right),issue,[#nm#display],[·#(n)·])}
      v(3pt);line(length:100%,stroke:.4pt)
    }
  }
  let foot()={
    set text(font:face,size:7.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    if g("received")!="" or g("revised")!=""{[#if g("received")!=""{[收稿日期：#g("received")]}#h(1em)#if g("revised")!=""{[修回日期：#g("revised")]}];parbreak()}
    if p("funding")!=""{[基金项目：#p("funding")];parbreak()}
    if p("funding_en")!=""{[Foundation Items: #p("funding_en")];parbreak()}
    if p("corresponding_note")!=""{[通信作者：#p("corresponding_note")]}
  }
  let paragraph(c,en:false,ins:6pt,space:6pt)=block(width:100%,breakable:true,below:space,{
    set text(font:if en{serif}else{face},size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ins,all:true),leading:5pt,spacing:5pt,justify:true)
    c
  })
  let front()={
    v(9mm)
    middle(meta.title,font:hei,fs:16pt,weight:"bold",lead:8pt)
    if people.len()>0{v(6pt);men()}
    if s("abstract")!=[]{v(9pt);paragraph([#strong[摘要：]#s("abstract")],ins:0pt)}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")],ins:0pt)}
    let codes=(("clc","中图分类号："),("doc_code","文献标识码："),("article_no","文章编号：")).filter(((k,l))=>g(k)!="")
    for (k,l) in codes{paragraph([#strong(l)#g(k)],ins:0pt)}
    if g("doi")!=""{paragraph([#strong[DOI: ]#g("doi")],ins:0pt)}
    if g("title_en")!=""{v(6pt);middle(g("title_en"),font:serif,fs:16pt,weight:"bold",lead:6pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);men(en:true)}
    if s("abstract-en")!=[]{v(6pt);paragraph([#strong[Abstract: ]#s("abstract-en")],en:true,ins:0pt)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ")],en:true,ins:0pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  let footer=context if here().page()==1 and p("article_page_id")!=""{
    align(right,text(p("article_page_id"),size:8pt,font:serif))
  }
  set page(width:210mm,height:285.04mm,columns:1,margin:(x:65.75pt,top:85.05pt,bottom:70.9pt),header:header,header-ascent:24.1pt,
    footer:footer,footer-descent:32.6pt,numbering:none)
  set columns(gutter:21.3pt)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:8pt,spacing:8pt,justify:true)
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
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context if f.caption!=none and here().page()>f.location().page(){
          middle([表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body],font:hei)
          v(5pt)
        })
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Tab. #f.caption.counter.display(f.caption.numbering) #it.body],font:serif,fs:7.5pt,lead:5pt)
          }
          parts.last()
          v(5pt)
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
  align(center,block(width:wide,front()))
  if g("received")!="" or g("revised")!="" or p("funding")!="" or p("funding_en")!="" or p("corresponding_note")!=""{
    box(width:0pt,hide(footnote(numbering:_=>[],foot())))
  }
  set page(columns:2)
  slots.body
  if not blind and s("acknowledgements")!=[]{middle([致谢],font:hei,fs:14pt,weight:"bold");s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    heading([参考文献],numbering:none)
    {set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt);set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:5pt,spacing:5pt,justify:false);(slots.at("bib_manual", default: none))}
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
  if not blind and s("biography")!=[]{
    heading([\[作者简介\]],numbering:none)
    set text(font:face,size:9pt)
    if p("portrait")!=""{grid(columns:(22mm,1fr),column-gutter:5pt,image("/"+p("portrait"),width:22mm,height:28mm,fit:"contain"),s("biography"))}
    else{s("biography")}
  }
}
