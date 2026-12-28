#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflicts","anonymous_conflicts"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=none
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=zh-kai
  let fs=zh-fangsong
  let journal=[中国科学: 数学]
  let units-of(a,k)=a.affiliation_list.filter(u=>u.name!="").map(u=>if k=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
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
        let lab=ids.map(i=>str(i+1)).join(",")
        let corr=if a.at("corresponding",default:false){"*"}else{""}
        [#a.at(key)#if lab+corr!=""{super(lab+corr)}]
      }).join(", "),s:if en{12pt}else{14pt},font:if en{serif}else{kai})
      for (i,u) in units.enumerate(){
        let label=if not en{u}else{
          selected.map(a=>{
            let at=units-of(a,"affiliation").position(x=>x==u)
            if at==none{""}else{units-of(a,aff).at(at,default:"")}
          }).find(s=>s!="")
        }
        if label!=none and label!=""{
          let lab=super(str(i+1))
          textline([#lab #label],s:8pt)
        }
      }
    }
  }
  let vol=if get("volume")!=""{[第#get("volume") 卷]}else{[]}
  let issue=if get("issue")!=""{[第#get("issue") 期]}else{[]}
  let fields=[#vol #h(3mm) #issue]
  let head=context{
    let p=here().page()
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if p==1{
      grid(columns:(2fr,1fr),align:(left,right),textline(journal,s:9pt),fields)
      textline([SCIENTIA SINICA Mathematica],s:9pt)
    }else if calc.even(p){
      let first=authors.first(default:(:)).at("name",default:"")
      let short=if get("short_title")!=""{get("short_title")}else{meta.title}
      let run=if short.clusters().len()>32{short.clusters().slice(0,31).join("")+"…"}else{short}
      textline([#if first!=""{first+if authors.len()>1{"等: "}else{": "}}#run],s:9pt)
    }else{align(right,textline([#journal #h(3mm) #fields],s:9pt))}
    v(3pt);line(length:100%,stroke:.7pt)
  }
  let foot=context{
    let p=here().page()
    if p==1{
      if get("copyright_notice")!=""{textline(get("copyright_notice"),s:8pt)}
    }else{align(if calc.even(p){left}else{right},text(counter(page).display("1"),size:9pt))}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:280mm,margin:(x:25mm,top:33mm,bottom:28mm),header:head,header-ascent:11mm,footer:foot,footer-descent:6mm)
  set text(font:serif,lang:"zh",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),justify:true,leading:5.72pt,spacing:5.72pt)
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
  set math.equation(numbering:n=>[(#calc.max(counter(heading).get().first(default:0),1).#n)],number-align:end,supplement:[式])
  show heading.where(level:1):it=>{counter(math.equation).update(0);it}
  set footnote(numbering:"1)")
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
  textline(strong(if get("article_type")==""{[论文]}else{get("article_type")}),s:12pt,font:sans)
  if not blind and get("citation_en")!=""{textline([英文引用格式: #get("citation_en")],s:8pt)}
  v(30pt)
  textline(meta.title,s:22pt,font:sans,gap:8pt,weight:"bold")
  if get("subtitle")!=""{textline(get("subtitle"),s:10pt,font:kai)}
  v(12pt)
  people()
  let emails=authors.filter(a=>a.at("email",default:"")!="")
  if emails.len()>0{textline([E-mail: #emails.map(a=>link("mailto:"+a.email,a.email)).join(", ")],s:8pt)}
  if not blind and get("manuscript_note")!=""{textline(get("manuscript_note"),s:8pt)}
  let dates=(("收到日期: ","received"),("接受日期: ","accepted"),("网络出版日期: ","online")).filter(((l,k))=>get(k)!="")
  if dates.len()>0{textline(dates.map(((l,k))=>[#l#get(k)]).join([; ]),s:8pt)}
  if not blind and get("funding")!=""{v(6pt);textline(get("funding"),s:8pt)}
  if has("abstract") or meta.keywords_list.len()>0 or get("msc")!=""{
    v(17pt)
    block(width:100%,inset:(x:7pt,y:7pt),stroke:(top:.8pt+gray,bottom:.8pt+gray),breakable:true,{
      if has("abstract"){textline(tag([摘要],slots.abstract),font:fs)}
      if meta.keywords_list.len()>0{v(5pt);textline(tag([关键词],meta.keywords_list.join(", ")),font:fs)}
      if get("msc")!=""{v(5pt);textline([#strong[MSC (2020) 主题分类] #text(get("msc"),font:fs)])}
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
    v(15pt);textline(tag([致谢],slots.acknowledgements),s:9.5pt,font:kai,gap:5.5pt)
  }
  if get("ai_declaration")!=""{v(10pt);textline(tag([人工智能使用声明],get("ai_declaration")),s:9pt,font:kai)}
  if get("supplements")!=""{v(10pt);textline(tag([补充材料],get("supplements")),font:fs)}
  if get("conflicts")!=""{v(8pt);textline(tag([利益冲突],get("conflicts")),s:9.5pt)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading(numbering:none)[参考文献]
    render-bib(slots.at("bib_manual",default:none), size:8pt, leading:4.5pt, entry-spacing:4.5pt)
    for e in slots.bib_entries{
      block(below:4.5pt,breakable:true,{
        set text(font:serif,size:8pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.65em,e.label,e.body)}
      })
    }
  }
  if has("appendix"){
    heading(numbering:none)[附录]
    set heading(numbering:"A.1")
    counter(heading).update(0)
    slots.appendix
  }
  if get("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(12mm)
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt)
    if get("title_en")!=""{textline(get("title_en"),s:15pt,weight:"bold")}
    v(10pt)
    people(en:true)
    if has("abstract-en"){v(12pt);textline(tag([Abstract],slots.at("abstract-en")),s:9pt)}
    if meta.keywords_en_list.len()>0{v(6pt);textline(tag([Keywords],meta.keywords_en_list.join(", ")),s:8pt)}
    let m=if get("msc_en")!=""{get("msc_en")}else{get("msc")}
    if m!=""{textline([#strong[MSC(2020)] #m],s:9pt)}
    if get("doi")!=""{textline([doi: #get("doi")],s:9pt)}
  }
}
