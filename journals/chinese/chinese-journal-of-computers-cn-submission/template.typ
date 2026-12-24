#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind; let aa=if blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let latin=latin-serif; let cn=latin+zh-serif; let sans=zh-sans+latin
  let fang=zh-fangsong+latin; let kai=zh-kai+latin
  let full=170mm
  let unit-list(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let units=aa.map(a=>unit-list(a,"affiliation")).flatten().dedup()
  let plain(c,font:cn,size:10.5pt,weight:"regular",lead:5pt,just:false)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:2pt,justify:just)
    c
  })
  let mid(c,font:cn,size:10.5pt,weight:"regular",lead:5pt)=align(center,plain(c,font:font,size:size,weight:weight,lead:lead))
  let number-tag(i)=str(i+1)+")"
  let visible-name(a,en:false)={
    if en{
      let w=a.at("name_en",default:"")
      if w==""{""}else{
        let parts=w.split(" ")
        if a.name.match(regex("^[\\p{Han}·]+$"))!=none and parts.len()>1{upper(parts.first())+" "+parts.slice(1).join(" ")}else{w}
      }
    }else{a.name}
  }
  let people(en:false)={
    let names=aa.filter(a=>visible-name(a,en:en)!="")
    if names.len()>0{
      mid(names.map(a=>{
        let idxs=unit-list(a,"affiliation").dedup().map(u=>units.position(i=>i==u)).filter(i=>i!=none)
        let name=visible-name(a,en:en)
        [#name#if idxs.len()>0{super(idxs.map(number-tag).join(","))}]
      }).join(if en{[　]}else{[　　]}),font:if en{latin}else{fang},size:if en{10.5pt}else{16pt})
      v(5pt)
      for (i,u) in units.enumerate(){
        let t=if not en{u}else{
          let translations=aa.map(a=>{
            let k=unit-list(a,"affiliation").position(c=>c==u)
            if k!=none{unit-list(a,"affiliation_en").at(k,default:"")}else{""}
          }).filter(x=>x!="")
          translations.at(0,default:"")
        }
        if t!=""{mid([#super(number-tag(i))（#t）],size:7.5pt,font:if en{latin}else{cn},lead:3pt)}
      }
    }
  }
  let contact(a)={
    let details=(
      a.at("degree",default:""),a.at("title",default:""),
      if a.at("ccf_member",default:"")!=""{[中国计算机学会（CCF）会员#a.ccf_member]}else{""},
      if a.at("research",default:"")!=""{[主要研究领域为#a.research]}else{""},
      if a.at("email",default:"")!=""{[E-mail: #link("mailto:"+a.email,a.email)]}else{""},
    ).filter(x=>x!="")
    if details.len()>0{
      let role=if a.at("corresponding",default:false)==true{[（通信作者）]}else{[]}
      [#a.name#role，#details.join[，]。]
    }else{[]}
  }
  let first=aa.at(0,default:(:))
  let phone=if get("first_phone")!=""{get("first_phone")}else{first.at("phone",default:"")}
  let details=if blind{[]}else{
    if get("funding")!=""{[本课题得到#get("funding")资助。]}
    for a in aa{contact(a)}
    if get("contact_address")!=""{[通讯地址：#get("contact_address")。]}
    if phone!=""{[第一作者手机号码：#phone。]}
  }
  let footer-note=if details==[] or details==none{[]}else{
    line(length:41mm,stroke:.45pt); v(3pt)
    plain(details,size:7.5pt,lead:2.5pt,just:true)
  }
  let heading-matter=context{
    let p=here().page(); let h=get("running_title")
    let short=if h!=""{h}else{meta.title.clusters().slice(0,calc.min(24,meta.title.clusters().len())).join("")}
    set text(size:9pt,font:cn,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    if p==1{
      mid([计　算　机　学　报],size:9pt,lead:2pt); mid([CHINESE JOURNAL OF COMPUTERS],font:latin,size:9pt,lead:2pt)
      v(4pt);line(length:100%,stroke:.45pt);v(1pt);line(length:100%,stroke:.45pt)
    }else{
      if calc.even(p){
        grid(columns:(1fr,auto,1fr),align:(left,center,right),str(p),[计　算　机　学　报],[])
      }else{
        let lead=if first!=(:){[ #first.name#if aa.len()>1{[等]}：]}else{[]}
        grid(columns:(1fr,auto,1fr),align:(left,center,right),[],[#lead#short],str(p))
      }
      v(3pt);line(length:100%,stroke:.45pt)
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(x:20mm,top:29mm,bottom:25mm),header-ascent:10mm,footer-descent:2mm,
    header:heading-matter,footer:context if here().page()==1 and footer-note!=[]{footer-note})
  set columns(gutter:8mm)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show regex("[!-~]{45,}"): it=>it.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let front={
    mid(meta.title,font:sans,size:22pt,weight:"bold",lead:8pt)
    if aa.len()>0{v(10pt);people()}
    v(9pt)
    pad(x:5mm,{
      if has("abstract"){plain([#text([摘　要],font:sans,weight:"bold")#h(1em)#slots.abstract],size:9pt,lead:6pt,just:true)}
      if meta.keywords_list.len()>0{
        v(3pt);plain([#text([关键词],font:sans,weight:"bold")#h(1em)#meta.keywords_list.join("；")],size:9pt)
      }
      if get("clc")!=""{v(3pt);plain([#text([中图法分类号],font:sans,weight:"bold")#h(1em)#get("clc")],size:9pt)}
    })
    if get("title_en")!=""{v(12pt);mid(get("title_en"),font:latin,size:14pt,weight:"bold",lead:5pt)}
    if aa.any(a=>visible-name(a,en:true)!=""){v(8pt);people(en:true)}
    pad(x:5mm,{
      if has("abstract-en"){
        v(8pt);plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")],font:latin,size:10.5pt,lead:6pt,just:true)
      }
      if meta.keywords_en_list.len()>0{
        v(5pt);plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")],font:latin,size:10.5pt)
      }
    })
    v(13pt)
  }
  context{
    if query(footnote).len()>0 or measure(front,width:full).height>560pt{
      set page(columns:1); front
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
    }
  }
  set heading(numbering:"1.1")
  show heading:it=>{
    let lv=it.level; let size=if lv==1{14pt}else{10.5pt}; let font=if lv<=2{sans}else{cn}
    block(above:if lv==1{9pt}else{6pt},below:if lv==1{5pt}else{3pt},sticky:true,plain(it,font:font,size:size,weight:if lv<=2{"bold"}else{"regular"},lead:3pt))
  }
  let fn=counter(footnote)
  let page-number(i,p)=context{
    let on=query(footnote).filter(f=>f.location().page()==p)
    let at=if on.len()>0{fn.at(on.first().location()).at(0,default:i)}else{i}
    str(calc.max(1,i - at + 1))
  }
  set footnote(numbering:i=>context page-number(i,here().page()))
  set footnote.entry(indent:0pt,clearance:7pt,gap:2pt,separator:line(length:38mm,stroke:.4pt))
  show footnote.entry:it=>context {
    let l=it.note.location(); plain([#link(l,super(page-number(fn.at(l).first(),l.page())))#h(.6em)#it.note.body],size:7.5pt,lead:3pt)
  }
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show math.equation:set text(size:10.5pt); show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center); show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.5pt,spacing:0pt)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,inset:(x:1.5pt,y:2pt),align:center+horizon)
  show table:set text(font:cn,size:9pt); show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.55pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  show raw:set text(font:mono-stack,size:9pt); show raw.where(block:true):oni-raw-block
  let kinds=(theorem:"定理",lemma:"引理",definition:"定义",proof:"证明",example:"例",proposition:"命题",algorithm:"算法",remark:"注")
  show figure:f=>{
    if f.kind not in kinds.keys(){f}else{
      let word=upper(f.kind.first())+f.kind.slice(1)
      show text.where(text:word):_=>kinds.at(f.kind)
      set text(font:cn,size:if f.kind=="algorithm"{9pt}else{10.5pt})
      f
    }
  }
  slots.body
  if not blind and has("acknowledgements"){
    v(6pt);plain([#strong[致　谢]#h(1em)#slots.acknowledgements],font:kai,size:9pt,just:true)
  }
  if has("bibliography") and slots.bibliography!=none and slots.bibliography!=[]{
    block(sticky:true,above:8pt,below:6pt,mid([参考文献],font:sans,size:10.5pt))
    render-bib(slots.bibliography,size:7.5pt,leading:3pt,entry-spacing:2pt,hanging-indent:12pt)
  }
  if has("appendix"){
    v(6pt)
    set heading(numbering:"A.1"); counter(heading).update(0)
    show heading.where(level:1):x=>context{
      let i=counter(heading).at(x.location()).first()
      block(sticky:true,above:6pt,below:3pt,plain([附录 #numbering("A",i)#h(.5em)#x.body],font:sans,size:9pt,weight:"bold"))
    }
    set text(size:9pt); slots.appendix
  }
  if not blind and (has("biography") or aa.any(a=>a.at("biography_en",default:"")!="")){
    v(7pt)
    if has("biography"){
      show figure.where(kind:image):f=>f.body; show image: set align(left)
      plain(slots.biography,font:latin+zh-serif,size:9pt,just:true)
    }
    for a in aa{
      if a.at("biography_en",default:"")!=""{
        v(4pt);plain([#strong(visible-name(a,en:true))#h(.3em)#a.biography_en],font:latin,size:9pt,just:true)
      }
    }
  }
  if not blind and get("background_en")!=""{
    block(sticky:true,above:9pt,below:3pt,plain([Background],font:latin,size:9pt,weight:"bold"))
    set text(font:latin,size:9pt,lang:"en")
    set par(first-line-indent:(amount:1em,all:true),leading:4pt,spacing:4pt,justify:true)
    for p in get("background_en").split("\n\n"){par(p)}
  }
}
