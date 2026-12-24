#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:none) not in (none,[])
  let roman=latin-serif
  let cn=(..roman,..zh-serif)
  let hei=(..roman,..zh-sans)
  let kai=(..roman,..zh-kai)
  let units-of(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let units=aa.map(a=>units-of(a,"affiliation")).flatten().dedup()
  let lines(c,font:cn,n:10.5pt,bold:false,gap:0pt,justify:false)=block(width:100%,{
    set text(font:font,size:n,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:justify)
    c
  })
  let mk-names(en:false)={
    let field=if en{"name_en"}else{"name"}
    let t=aa.filter(a=>a.at(field,default:"")!="")
    if t.len()>0{
      lines(t.map(a=>{
        let ids=units-of(a,"affiliation").dedup().map(u=>units.position(x=>x==u)).filter(x=>x!=none)
        [#a.at(field)#if ids.len()>0{super(ids.map(x=>str(x+1)).join(","))}]
      }).join(if en{[, ]}else{[　]}),font:if en{roman}else{cn},n:if en{10.5pt}else{14pt},gap:5pt)
      v(4pt)
      for (i,unit) in units.enumerate(){
        let name=if not en{unit}else{
          let found=aa.map(a=>{
            let idx=units-of(a,"affiliation").position(x=>x==unit)
            if idx==none{""}else{units-of(a,"affiliation_en").at(idx,default:"")}
          }).filter(x=>x!="")
          found.at(0,default:"")
        }
        if name!=""{lines([#super(str(i+1)) (#name)],font:if en{roman}else{cn},n:9pt,gap:4pt)}
      }
    }
  }
  let head=context{
    let n=here().page()
    set text(font:cn,size:9pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    if n==1{
      grid(columns:(1fr,auto),align:(left,right),[计　算　机　研　究　与　发　展],link("https://crad.ict.ac.cn"))
      v(4pt);[Journal of Computer Research and Development]
      v(4pt);line(length:100%,stroke:.45pt)
    }else if calc.odd(n){
      align(center,[计　算　机　研　究　与　发　展]);v(3pt);line(length:100%,stroke:.4pt)
    }
  }
  let fn=counter(footnote)
  let circ(i)=if i<=20 and i>0{str.from-unicode(0x2460+i - 1)}else{str(i)}
  show:oni-academic-defaults
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(left:17mm,right:17mm,top:22mm,bottom:15mm),columns:2,header:head,header-ascent:6mm)
  set columns(gutter:21.25pt)
  set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:20.7pt,spacing:20.7pt,justify:true)
  show regex("[!-~]{46,}"):it=>it.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  let front={
    v(18pt)
    lines(meta.title,font:hei,n:16pt,bold:true,gap:8pt)
    if aa.len()>0{
      v(10pt);mk-names()
      if g("first_email")!=""{v(4pt);lines([( #link("mailto:"+g("first_email"),g("first_email")) )],n:9pt)}
    }
    if g("title_en")!=""{
      v(12pt);lines(g("title_en"),font:roman,n:14pt,bold:true,gap:6pt)
    }
    if aa.any(a=>a.at("name_en",default:"")!=""){v(9pt);mk-names(en:true)}
    if has("abstract-en"){v(12pt);lines([#strong[Abstract]#h(.75em)#slots.at("abstract-en")],font:roman,gap:5pt,justify:true)}
    if meta.keywords_en_list.len()>0{v(4pt);lines([#strong[Key words]#h(.75em)#meta.keywords_en_list.join("; ")],font:roman,gap:5pt)}
    if has("abstract"){v(12pt);lines([#strong[摘要]#h(.75em)#slots.abstract],font:kai,gap:20.7pt,justify:true)}
    if meta.keywords_list.len()>0{v(5pt);lines([#strong[关键词]#h(.75em)#meta.keywords_list.join("；")],font:kai,gap:8pt)}
    if g("clc")!=""{v(7pt);lines([#strong[中图法分类号]#h(.75em)#g("clc")])}
    v(10pt)
  }
  context{
    if measure(front,width:176mm).height>550pt{
      set page(columns:1);front
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
    }
  }
  let contact=aa.find(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  let has-credit=not blind and (g("funding")!="" or g("funding_en")!="" or contact!=none)
  if has-credit{
    footnote(numbering:_=>[],{
      if g("funding")!=""{[基金项目：#g("funding")];parbreak()}
      if g("funding_en")!=""{g("funding_en");parbreak()}
      if contact!=none{[通信作者：#contact.name（#link("mailto:"+contact.email,contact.email)）]}
    })
  }
  set heading(numbering:"1.1")
  show heading:it=>{
    let d=it.level
    let n=if d==1{12pt}else{10.5pt}
    block(sticky:true,above:if d==1{13pt}else{9pt},below:6pt,lines(it,font:hei,n:n,bold:d<=2,gap:5pt))
  }
  set footnote(numbering:i=>context{
    let here-p=here().page()
    let notes=query(footnote)
    let first=notes.slice(if has-credit and notes.len()>0{1}else{0}).find(f=>f.location().page()==here-p)
    let base=if first==none{i}else{fn.at(first.location()).first()}
    circ(calc.max(1,i - base + 1))
  })
  set footnote.entry(indent:0pt,clearance:6pt,gap:3pt,separator:line(length:35mm,stroke:.4pt))
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:6.6pt,spacing:6.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:cn,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(stroke:none,inset:(x:1.7pt,y:2.3pt),align:center+horizon)
  show table:it=>{
    let tr=it.children.at(0,default:none)
    if tr!=none and tr.func()==table.header and not it.children.any(c=>c.func()==table.hline){
      table(columns:it.columns,align:it.align,table.header(table.hline(stroke:1pt),..tr.children,table.hline(stroke:.45pt)),
        ..it.children.slice(1),table.hline(stroke:1pt))
    }else{it}
  }
  let fig-number(f)=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
  let bilingual(f,txt)=context if txt!=[] and f.numbering!=none{
    align(center,lines([#(if f.kind==image{"Fig."}else{"Table"}) #fig-number(f)#h(.5em)#txt],
      font:if f.kind==image{roman}else{hei},n:9pt,bold:f.kind==table,gap:6.6pt))
  }
  show figure.where(kind:image):f=>{
    show grid:it=>{show block.where(above:.35em):a=>block(above:4pt,a.body);it}
    show figure.caption.where(position:bottom):c=>context{
      let hit=query(<crad-fig-en>).find(v=>v.value.loc==f.location())
      if hit!=none{bilingual(f,hit.value.text)}
      c
    }
    show block.where(above:.35em):a=>if a.body.func()==align{a}else{
      [#metadata((loc:f.location(),text:a.body))<crad-fig-en>]
    }
    f
  }
  show figure.where(kind:table):f=>{
    set text(font:hei,weight:"bold")
    let x=if f.body.func()==[].func(){f.body.children.last(default:[])}else{[]}
    show figure.caption.where(position:top):c=>{
      {show block.where(above:.35em):a=>if a.body.func()!=align{bilingual(f,a.body)};x}
      c
    }
    show block.where(above:.35em):a=>if a.body.func()==align{a}
    f
  }
  show raw:set text(font:mono-stack,size:9pt)
  show raw.where(block:true):oni-raw-block
  let env=(theorem:"定理",lemma:"引理",definition:"定义",proof:"证明",example:"例",algorithm:"算法",proposition:"命题",remark:"注")
  show figure:f=>{
    if f.kind not in env.keys(){f}else{
      let text-kind=upper(f.kind.first())+f.kind.slice(1)
      show text.where(text:text-kind):_=>env.at(f.kind)
      set par(leading:5pt,spacing:5pt);f
    }
  }
  slots.body
  if not blind and has("author-contributions"){lines([#strong[作者贡献声明：]#slots.at("author-contributions")],gap:5pt,justify:true)}
  if not blind and has("acknowledgements"){lines([#strong[致谢：]#slots.acknowledgements],gap:5pt,justify:true)}
  if has("bibliography") and slots.bibliography not in (none,[],[ ]){
    v(8pt);align(center,lines([参 考 文 献],n:10.5pt,bold:true,gap:0pt))
    show block:it=>[#it.body]
    render-bib(slots.bibliography,size:7.5pt,leading:8.1pt,entry-spacing:8.1pt,hanging-indent:12pt)
  }
  if has("appendix"){
    v(8pt);lines([附录],font:hei,n:10.5pt,bold:true)
    set heading(numbering:"A.1")
    counter(heading).update(0)
    slots.appendix
  }
  if not blind{
    for k in ("biography-en","biography"){
      if has(k){v(5pt);lines(slots.at(k),font:if k=="biography"{cn}else{roman},n:9pt,gap:5pt)}
    }
  }
}
