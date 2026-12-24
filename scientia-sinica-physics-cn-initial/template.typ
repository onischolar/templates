#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let equal(a)=a.at("equal_contribution",default:false)
  let has-equal=authors.filter(equal).len()>1
  let get(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=none
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let fs=(..latin-serif,..zh-fangsong)
  let journal=[中国科学: 物理学 力学 天文学]
  let circle(n)=numbering("①",n)
  let units-of(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let units=authors.map(a=>units-of(a,"affiliation")).flatten().dedup()
  let textline(c,s:10pt,font:serif,gap:5pt,weight:"regular")=block(breakable:true,{
    set text(font:font,size:s,weight:weight)
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    c
  })
  let tag(k,c)=[#text(weight:"bold",k)#h(.8em)#c]
  let people(en:false)={
    let key=if en{"name_en"}else{"name"}
    let aff=if en{"affiliation_en"}else{"affiliation"}
    let selected=authors.filter(a=>a.at(key,default:"")!="")
    if selected.len()>0{
      textline(selected.map(a=>{
        let ids=units-of(a,"affiliation").dedup().map(u=>units.position(x=>x==u)).filter(i=>i!=none)
        let lab=ids.map(i=>if en{str(i+1)}else{circle(i+1)}).join(if en{","}else{""})
        let corr=if a.at("corresponding",default:false){"*"}else{""}
        let eq=if has-equal and equal(a){"††"}else{""}
        [#a.at(key)#if lab+corr+eq!=""{super(lab+corr+eq)}]
      }).join(", "),s:if en{12pt}else{14pt},font:if en{serif}else{kai})
      for (i,u) in units.enumerate(){
        let label=if not en{u}else{
          selected.map(a=>{
            let at=units-of(a,"affiliation").position(x=>x==u)
            if at==none{""}else{units-of(a,aff).at(at,default:"")}
          }).find(s=>s!="")
        }
        if label!=none and label!=""{
          let lab=if en{super(str(i+1))}else{circle(i+1)}
          textline([#lab #label],s:8pt)
        }
      }
    }
  }
  let head=context{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if here().page()==1{
      textline(journal,s:10pt,font:sans)
      textline([SCIENTIA SINICA Physica, Mechanica & Astronomica],s:8pt)
    }else{
      let first=authors.first(default:(:)).at("name",default:"")
      textline([#if first!=""{first+if authors.len()>1{"等. "}else{". "}}#journal],s:9pt)
    }
    v(3pt);line(length:100%,stroke:.4pt)
  }
  let foot=context if here().page()>1{
    textline(counter(page).display("1"),s:9pt)
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:34mm,bottom:43mm),header:head,header-ascent:10mm,footer:foot,footer-descent:7.5mm)
  set text(font:serif,lang:"zh",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:hd=>{
    let level=calc.min(hd.level,4)
    set text(font:sans,weight:"bold",size:if level==1{12pt}else{10.5pt})
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    block(sticky:true,above:if level==1{17pt}else{8pt},below:if level==1{8pt}else{4.5pt},{
      if hd.numbering!=none{
        context {
          let seq=counter(heading).get()
          if seq.first(default:0)>0{numbering(hd.numbering,..seq);h(1em)}
        }
      }
      hd.body
    })
  }
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  set footnote(numbering:n=>str(n - if has-equal{1}else{0})+")")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  let translation(f,label,c)=context{
    if f.caption!=none and f.numbering!=none{
      textline([#strong[#label #f.caption.counter.display(f.numbering)]#h(.8em)#c],s:8pt)
    }
  }
  show figure.where(kind:image):f=>{
    show grid:it=>{
      show block.where(above:.35em):a=>block(above:4pt,a.body)
      it
    }
    show block.where(above:.35em):b=>if b.body.func()==align{b}else{translation(f,"Figure",b.body)}
    f
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    let c=f.body.at("children",default:())
    if f.caption!=none and c.len()==2 and c.first().func()==table{
      block(breakable:true,{
        f.caption
        {show block.where(above:.35em):b=>if b.body.func()!=align{translation(f,"Table",b.body)};c.last()}
        c.first()
        {show block.where(above:.35em):b=>if b.body.func()==align{b};c.last()}
      })
    }else{f}
  }
  set table(stroke:none,inset:(x:5pt,y:4pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let tr=t.children.first(default:none)
    if tr!=none and tr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1pt),..tr.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  textline([#strong[论文]#if get("topic")!=""{h(2em);get("topic")}],s:11pt,font:sans)
  v(31pt)
  textline(meta.title,s:22pt,font:sans,gap:8pt,weight:"bold")
  v(12pt)
  people()
  if has-equal{
    footnote(numbering:_=>[],[#strong[††] 同等贡献 (These authors contributed equally to the work)])
  }
  let corresponding=authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")
  if corresponding.len()>0{
    textline([#text("*")联系人, E-mail: #corresponding.map(a=>link("mailto:"+a.email,a.email)).join(", ")],s:8pt)
  }
  if not blind and get("funding")!=""{v(9.5pt);textline(get("funding"),s:8pt)}
  if has("abstract") or meta.keywords_list.len()>0 or get("pacs")!=""{
    v(17pt)
    block(width:100%,inset:(x:7pt,y:7pt),stroke:(top:.8pt+gray,bottom:.8pt+gray),breakable:true,{
      if has("abstract"){textline(tag([摘要],slots.abstract),font:fs)}
      if meta.keywords_list.len()>0{v(5pt);textline(tag([关键词],meta.keywords_list.join(", ")),font:fs)}
      if get("pacs")!=""{v(5pt);textline([#strong[PACS:] #get("pacs")])}
    })
    v(15pt)
  }
  {
    show heading.where(level:1):h=>if h.body in ([引言],[前言],[Introduction]){
      context counter(heading).update(0)
    }else{h}
    slots.body
  }
  if not blind and has("acknowledgements"){
    v(15pt);textline(tag([致谢],slots.acknowledgements),s:9.5pt,font:fs,gap:5.5pt)
  }
  if has("bibliography"){
    heading(numbering:none)[参考文献]
    show block:b=>[#b.body]
    render-bib(slots.bibliography,size:8pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:14pt)
  }
  if has("appendix"){
    heading(numbering:none)[附录]
    set heading(numbering:"A.1")
    counter(heading).update(0)
    slots.appendix
  }
  if get("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt)
    if get("title_en")!=""{align(center,textline(get("title_en"),s:16pt,weight:"bold"))}
    v(10pt)
    align(center,people(en:true))
    if has("abstract-en"){v(12pt);textline(slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0{v(6pt);textline(meta.keywords_en_list.join(", "),s:9pt,weight:"bold")}
    if get("pacs")!=""{textline([#strong[PACS:] #get("pacs")],s:9pt,weight:"bold")}
  }
}
