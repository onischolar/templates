#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  let blind=meta.is_blind; let aa=if blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let latin=latin-serif; let cn=latin+zh-serif; let sans=zh-sans+latin
  let fang=zh-fangsong+latin; let kai=zh-kai+latin
  let en-body=meta.lang_code.starts-with("en"); let full=171mm
  let unit-list(a,k)=a.affiliation_list.filter(u=>u.name!="").map(u=>if k=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let units=aa.map(a=>unit-list(a,"affiliation")).flatten().dedup()
  let plain(c,font:cn,size:10.5pt,weight:"regular",lead:5pt,just:false)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:2pt,justify:just)
    c
  })
  let mid(c,font:cn,size:10.5pt,weight:"regular",lead:5pt)=align(center,plain(c,font:font,size:size,weight:weight,lead:lead))
  let number-tag(i)=str(i+1)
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
        [#name#if units.len()>1 and idxs.len()>0{super(idxs.map(number-tag).join(","))}#if a.at("corresponding",default:false)==true{super("†")}]
      }).join(if en{[　]}else{[　　]}),font:if en{latin}else{fang},size:12pt)
      v(5pt)
      let locs=units.enumerate().map(((i,u))=>{
        let t=if not en{u}else{
          let translations=aa.map(a=>{
            let k=unit-list(a,"affiliation").position(c=>c==u)
            if k!=none{unit-list(a,"affiliation_en").at(k,default:"")}else{""}
          }).filter(x=>x!="")
          translations.at(0,default:"")
        }
        (i,t)
      }).filter(pair=>pair.last()!="")
      for (k,(i,t)) in locs.enumerate(){
        mid([#if k==0{[(]}#if units.len()>1{[ #number-tag(i). ]}#t#if k==locs.len()-1{[)]}else{[;]}],size:8pt,font:if en{latin}else{cn},lead:4pt)
      }
    }
  }
  let first=aa.at(0,default:(:))
  let facts=(if get("received")!=""{[收稿日期: #get("received")]}else{[]},if get("accepted")!=""{[录用日期: #get("accepted")]}else{[]}).filter(c=>c!=[])
  let emails=aa.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  let details={
    if facts.len()>0{plain(facts.join[；],size:8pt,lead:2pt)}
    if not blind{
      if emails.len()>0 or get("contact_phone")!="" {
        plain([#super("†")通信作者. #if emails.len()>0{[E-mail: #emails.map(a=>link("mailto:"+a.email,a.email)).join[；]]}#if get("contact_phone")!=""{[#if emails.len()>0{[；]}Tel.: #get("contact_phone")]}.],size:8pt,lead:2pt)
      }
      if get("editor_assigned")!=""{plain([本文责任编委: #get("editor_assigned").],size:8pt,lead:2pt)}; if get("funding")!=""{plain([#get("funding")资助。],size:8pt,lead:3pt,just:true)}
      if get("funding_en")!=""{plain([Supported by #get("funding_en").],size:8pt,lead:3pt,just:true)}
    }
  }
  let footer-note=if details==[] {[]}else{line(length:41mm,stroke:.4pt);v(2pt);details}
  let heading-matter=context{
    let p=here().page(); let h=get("running_title")
    let ttl=if en-body and get("title_en")!=""{get("title_en")}else{meta.title}; let short=if h!=""{h}else{short-word(ttl, if en-body{56}else{23})}
    let vno=get("volume");let ino=get("issue")
    let zh-v=if vno==""{[]}else{[第 #vno 卷]}
    let zh-i=if ino==""{[]}else{[第 #ino 期]}
    let en-v=if vno==""{[]}else{[Vol. #vno]}
    let en-i=if ino==""{[]}else{[No. #ino]}
    set text(size:8pt,font:cn,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    if p==1 {
      grid(columns:(1fr,auto,1fr),align:(left,center,right),
        [#zh-v #zh-i#linebreak()#get("issue_date")],
        [#text([控 制 理 论 与 应 用],font:kai,size:12pt)#linebreak()Control Theory & Applications],
        [#en-v #en-i#linebreak()#get("issue_date_en")])
      v(3pt);line(length:100%,stroke:.4pt);v(1pt);line(length:100%,stroke:.4pt)
    }else{
      let middle=if calc.even(p){if en-body{[Control Theory & Applications]}else{[控 制 理 论 与 应 用]}}else{
        if first==(:){short}else{[#(if en-body and visible-name(first,en:true)!=""{visible-name(first,en:true)}else{first.name})#if aa.len()>1{if en-body{[ et al.]}else{[等]}}: #short]}
      }
      let lh=if calc.even(p){str(p)}else if en-body{en-i}else{zh-i}
      let rh=if not calc.even(p){str(p)}else if en-body{en-v}else{zh-v}
      grid(columns:(1fr,auto,1fr),align:(left,center,right),lh,middle,rh)
      v(3pt);line(length:100%,stroke:.4pt)
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(inside:if en-body{21mm}else{22mm},outside:if en-body{18mm}else{17mm},top:28mm,bottom:17mm),header-ascent:2.5mm,header:heading-matter)
  set columns(gutter:7mm)
  set text(font:cn,size:11pt,lang:if en-body{"en"}else{"zh"},top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:if en-body{3pt}else{5pt},spacing:if en-body{3pt}else{5pt},justify:true)
  show regex("[!-~]{45,}"): it=>it.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let front={
    v(8mm); mid(meta.title,font:sans,size:17.5pt,weight:"bold",lead:8pt)
    if aa.len()>0{v(10pt);people()}
    v(9pt)
    pad(x:5mm,{
      if has("abstract"){plain([#text([摘　要],font:sans,weight:"bold")#h(1em)#slots.abstract],size:9pt,lead:6pt,just:true)}
      if meta.keywords_list.len()>0{
        v(3pt);plain([#text([关键词],font:sans,weight:"bold")#h(1em)#meta.keywords_list.join("；")],size:9pt)
      }
      if get("clc")!="" or get("document_code")!=""{plain([#if get("clc")!=""{[*中图分类号:* #get("clc")]}#if get("document_code")!=""{[　*文献标识码:* #get("document_code")]}],size:9pt)}
      if not blind and get("citation_cn")!=""{plain([*引用格式:* #get("citation_cn")],size:9pt)}
      if get("doi")!=""{plain([DOI: #link("https://doi.org/"+get("doi"),get("doi"))],size:9pt)}
    })
    if get("title_en")!=""{v(12pt);mid(get("title_en"),font:latin,size:17.5pt,weight:"bold",lead:5pt)}
    if aa.any(a=>visible-name(a,en:true)!=""){v(8pt);people(en:true)}
    pad(x:5mm,{
      if has("abstract-en"){
        v(8pt);plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")],font:latin,size:10.5pt,lead:6pt,just:true)
      }
      if meta.keywords_en_list.len()>0{
        v(5pt);plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")],font:latin,size:10.5pt)
      }
      if not blind and get("citation_en")!=""{plain([*Citation:* #get("citation_en")],font:latin,size:9pt)}
    })
    v(10pt)
  }
  context{
    if measure(front,width:full).height>560pt{
      set page(columns:1); if footer-note!=[]{place(bottom,float:true,clearance:3pt,footer-note)}; front
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front)); if footer-note!=[]{place(bottom,scope:"parent",float:true,clearance:3pt,footer-note)}
    }
  }
  set heading(numbering:"1.1")
  show heading:it=>{
    let lv=it.level; let size=if lv==1{12.5pt}else{11pt}; let font=if en-body{latin}else{sans}
    block(above:if lv==1{9pt}else{6pt},below:if lv==1{5pt}else{3pt},sticky:true,plain(it,font:font,size:size,weight:"bold",lead:3pt))
  }
  set footnote.entry(indent:0pt,clearance:6pt,gap:2pt,separator:line(length:36mm,stroke:.4pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt)
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show math.equation:set text(size:10.5pt); show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:4pt); show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em)); show figure.caption:set align(center)
  show figure.caption:set text(font:kai,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.5pt,spacing:0pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let lead=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if lead.starts-with("("){b}else{context mid([Fig. #f.caption.counter.display(f.numbering)#h(.65em)#b.body],font:latin,size:9pt,lead:2pt)}
    }else{b}
    f
  }
  set table(stroke:none,inset:(x:1.5pt,y:2pt),align:center+horizon)
  show table:set text(font:cn,size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:table):f=>context{
    let children=f.body.at("children",default:())
    let n=if f.caption==none{[]}else{f.caption.counter.display(f.numbering)}
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:if f.scope=="parent" or page.columns==1{(1fr,)*head.children.len()}else{t.columns},align:t.align,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    if f.caption!=none and children.len()==2 and children.first().func()==table {
      let content=block(breakable:true,above:5pt,below:5pt,{
        f.caption
        {show block.where(above:.35em):b=>if b.body.func()!=align{mid([Table #n#h(.65em)#b.body],font:latin,size:9pt,lead:2pt)};children.last()}
        v(6pt);children.first()
        {show block:b=>if b.body.func()==align{b};children.last()}
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,content)}else{content}
    }else{f}
  }
  show raw:set text(font:mono-stack,size:9pt); show raw.where(block:true):oni-raw-block
  let kinds=(theorem:"定理",lemma:"引理",definition:"定义",proof:"证明",example:"例",proposition:"命题",algorithm:"算法",remark:"注")
  show figure:f=>{
    if f.kind not in kinds.keys(){return f}
    let word=upper(f.kind.first())+f.kind.slice(1)
    show text.where(text:word):it=>if en-body{it}else{kinds.at(f.kind)}
    set text(font:cn,size:if f.kind=="algorithm"{9pt}else{10.5pt})
    if f.kind=="algorithm"{show line:l=>block(above:2pt,below:2pt,l);block(above:6pt,below:5pt,f)}
    else if f.kind=="proof"{block(above:4pt,below:5pt,f)}else{f}
  }
  slots.body
  if not blind and has("acknowledgements"){
    v(6pt);plain([#strong(if en-body{[Acknowledgements]}else{[致　谢]})#h(1em)#slots.acknowledgements],font:kai,size:9pt,just:true)
  }
  if has("bibliography") and slots.bibliography!=none and slots.bibliography!=[]{
    block(sticky:true,above:8pt,below:6pt,plain(strong(if en-body{[References:]}else{[参考文献:]}),font:sans,size:10.5pt))
    show block: b=>[ #b.body]; render-bib(slots.bibliography,size:7.5pt,leading:3pt,entry-spacing:2pt,hanging-indent:12pt)
  }
  if has("appendix"){
    v(6pt)
    set heading(numbering:"A.1"); counter(heading).update(0)
    show heading.where(level:1):x=>context{
      let i=counter(heading).at(x.location()).first()
      block(sticky:true,above:6pt,below:3pt,plain([#(if en-body{[Appendix]}else{[附录]}) #numbering("A",i)#h(.5em)#x.body],font:sans,size:9pt,weight:"bold"))
    }
    set text(size:9pt); slots.appendix
  }
  if not blind and (has("biography") or aa.any(a=>a.at("biography_en",default:"")!="")){
    v(7pt); plain([作者简介:],font:kai,size:9pt)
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
}
