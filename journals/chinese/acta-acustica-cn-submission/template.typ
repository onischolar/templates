#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let face=latin-serif.slice(0,-2)+zh-sans
  let serif=latin-serif
  let hei=latin-sans.slice(0,-2)+zh-sans
  let units(a,k)=a.affiliation_list.filter(u=>u.name!="").map(u=>if k=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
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
        [#a.at(nkey)#if ns.len()>0 or a.name==p("corresponding_author"){super([#ns.join(",")#if a.name==p("corresponding_author"){[†]}])}]
      }).join(if en{", "}else{"，"}),font:fn,fs:14pt,lead:4.1pt)
      for (i,u) in uni.enumerate(){
        let eu=people.map(a=>{
          let index=units(a,"affiliation").position(x=>x==u)
          if index==none{""}else{units(a,"affiliation_en").at(index,default:"")}
        }).find(t=>t!="")
        if not en or eu!=none{
          v(5pt)
          middle([(#(i + 1)#h(.6em)#(if en{emph(eu)}else{u}))],font:if en{serif}else{face},fs:10.5pt,lead:6pt)
        }
      }
    }
  }
  let foot()={
    set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if p("funding")!=""{[\* #p("funding")];parbreak()}
    if p("corresponding_note")!=""{[† 通讯作者:#p("corresponding_note")];parbreak()}
  }
  let paragraph(c,font:face,fs:10.5pt,lead:8pt)=block(width:100%,breakable:true,below:4pt,{
    set text(font:font,size:fs,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    c
  })
  let front()={
    middle([#meta.title#if p("funding")!=""{super[\*]}],font:hei,fs:20pt,weight:"bold",lead:8pt)
    if people.len()>0{v(6pt);men()}
  }
  let front-details()={
    if s("abstract")!=[]{v(0pt);paragraph([#strong[摘要 ]#s("abstract")],font:face,fs:10.5pt,lead:8pt)}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词 ]#meta.keywords_list.join(", ")],font:face,fs:10.5pt,lead:8pt)}
    if g("pacs")!=""{paragraph([#strong[PACS 数 ]#g("pacs")])}
    if g("title_en")!=""{v(6pt);middle(g("title_en"),font:serif,fs:20pt,weight:"regular",lead:5pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(4pt);men(en:true)}
    if s("abstract-en")!=[]{v(5pt);paragraph([#strong[Abstract ]#s("abstract-en")],font:serif,fs:10.5pt,lead:8pt)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Keywords ]#meta.keywords_en_list.join(", ") ],font:serif,fs:10.5pt,lead:8pt)}
    if g("pacs")!=""{paragraph([#strong[PACS number ]#g("pacs")],font:serif,fs:10.5pt,lead:8pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let d=it.level
    let f=if d==1{hei}else if d==2{hei}else{face}
    let nums=counter(heading).at(it.location())
    let prefix=if it.numbering!=none and nums.first()>0{if d<=3{[#numbering(it.numbering,..nums)#h(.65em)]}else{[(#nums.last())#h(.65em)]}}else{[]}
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    block(width:100%,sticky:true,above:if d==1{6pt}else{0pt},below:if d==1{6pt}else{0pt},
      text([#prefix#it.body],size:if d==1{15pt}else if d==2{14pt}else{12pt},font:f,weight:if d <=2{"bold"}else{"regular"}))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true); f.body}
      })
    }else{f}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  set figure(gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    let in-grid(x)=if x.func()==grid{(x,)}else if x.func()==[].func(){x.children.map(in-grid).flatten()}else{()}
    let grids=in-grid(f.body)
    let captions(x)={
      if x.func()==block and x.at("above",default:none)==.35em{(x.body,)}
      else if x.func()==[].func() or x.func()==grid{x.children.map(captions).flatten()}
      else if x.func() in (align,figure,grid.cell){captions(x.body)}
      else{()}
    }
    let rest=grids.map(captions).flatten()
    align(center,block(width:14cm,{
      if rest.len()>0{
        show grid:g=>{show block.where(above:.35em):_=>[];g}
        f
        block(width:100%,above:3pt,align(center,text(rest.join([；]),font:face,size:10.5pt)))
      }else{f}
    }))
  }
  let table-rule(x,y)=(top:if y==0{.65pt}else{none},bottom:.55pt,left:if x>0{.55pt}else{none})
  set table(stroke:table-rule,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show table:set table(stroke:table-rule)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show footnote.entry:set text(size:7.5pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let theorem=(Theorem:"定理",Definition:"定义",Lemma:"引理",Proof:"证明",Proposition:"命题",Corollary:"推论",Algorithm:"算法")
  show figure.where(kind:"theorem").or(figure.where(kind:"definition"),figure.where(kind:"lemma"),figure.where(kind:"proof"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"algorithm")):it=>{
    show regex("^(Theorem|Definition|Lemma|Proof|Proposition|Corollary|Algorithm)"):t=>text(theorem.at(t.text),font:hei,weight:"bold")
    it
  }
  front()
  front-details()
  if p("funding")!="" or p("corresponding_note")!=""{v(8pt);foot();v(12pt)}
  show heading.where(level:1):it=>if it.numbering!=none and it.body in ([绪论],[引言],[Introduction]){
    heading([引言],numbering:none);counter(heading).update(0)
  }else{it}
  slots.body
  if not blind and s("acknowledgements")!=[]{middle([致谢],font:hei,fs:14pt,weight:"bold");s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none)
    render-bib(slots.at("bib_manual", default: none), size:9pt, leading:5pt, entry-spacing:5pt, hanging-indent:6.3mm)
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
