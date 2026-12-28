#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let blind=meta.is_blind; let get(k)=meta.at(k,default:"")
  let authors=if blind{()}else{meta.authors}
  let units-in(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let blocks(a)=units-in(a,"affiliation").dedup()
  let units=authors.map(blocks).flatten().dedup()
  let face=zh-serif; let fmt(c,s:10.5pt,f:face,w:"regular")=text([#c],size:s,font:f,weight:w)
  let clear(body)=block(width:100%,{set par(first-line-indent:0pt,spacing:0pt);body})
  let ctr(c,s:9pt)=align(center,clear(fmt(c,s:s)))
  let bg=luma(202)
  let line-rule(th:.6pt)=line(length:100%,stroke:th)
  let final=get("accepted")==true
  let visible=final and not blind
  let aa=if visible{authors}else{()}
  let tag=[控　制　与　决　策]
  let name(a,en)=a.at(if en{"name_en"}else{"name"},default:"")
  let ctr(c)=align(center,clear(c))
  let volume=if get("volume")!=""{[第 #get("volume") 卷]}else{[]}
  let issue=if get("issue")!=""{[第 #get("issue") 期]}else{[]}
  let people(en:false)={
    let lang-authors=aa.filter(a=>name(a,en)!="")
    let rendered=lang-authors.map(a=>{
      let idx=blocks(a).map(u=>str(units.position(w=>w==u)+1)).join(",")
      let mark=idx+(if a.at("corresponding",default:false)==true{"†"}else{""})
      [#name(a,en)#if mark!=""{super(mark)}]
    })
    if rendered.len()>0{
      let choose(content)=if en{clear(content)}else{ctr(content)}
      choose(fmt(rendered.join([, ]),f:if en{latin-serif}else{zh-kai},s:12pt))
      v(4pt)
      let refs=units.enumerate().map(((i,u))=>{
        let alt=if en{lang-authors.map(a=>{
          let j=blocks(a).position(v=>v==u)
          if j!=none{units-in(a,"affiliation_en").at(j,default:"")}else{""}
        }).find(v=>v!="")}else{none}
        let text-unit=if not en{u}else if alt!=none{alt}else{""}
        if text-unit!=""{[#(i+1). #text-unit]}else{[]}
      }).filter(x=>x!=[])
      if refs.len()>0{choose(fmt([( #refs.join([； ]) )],s:9pt,f:if en{latin-serif}else{face}))}
    }
  }
  let header=context{
    let p=here().page()
    if p==1{
      let over=(if not final{[#volume #issue]}else{[]})
      let nums=if not final{
        [#if get("volume")!=""{[Vol.#get("volume") ]}#if get("issue")!=""{[No.#get("issue")]}]
      }else{[]}
      grid(columns:(1fr,1fr,1fr),align:(left,center,right),row-gutter:2.5pt,
        fmt(over,s:9pt),fmt(tag,s:12pt,f:zh-kai),fmt(nums,s:9pt,f:latin-serif),
        fmt(if not final{get("pub_date_cn")}else{""},s:9pt),fmt([Control　 and　 Decision],s:10pt,f:latin-serif,w:"bold"),fmt(if not final{get("pub_date_en")}else{""},s:9pt,f:latin-serif))
      v(3pt);line-rule(th:.63pt)
    }else{
      let even=calc.even(p)
      let short=if get("short_title")==""{meta.title}else{get("short_title")}
      let run=if short.clusters().len()>37{short.clusters().slice(0,36).join("")+"…"}else{short}
      let folio=fmt(counter(page).display(),s:10.5pt,f:zh-fangsong)
      let lead=if visible and aa.len()>0{aa.first().name+(if aa.len()>1{"等: "}else{": "})}else{""}
      let middle=if even{tag}else{[#lead#run]}
      grid(columns:(auto,1fr,auto),column-gutter:8pt,align:(left,center,right),
        if even{folio}else if not final{fmt(issue,s:10.5pt,f:zh-fangsong)}else{[]},
        fmt(middle,s:10.5pt,f:zh-kai),
        if not even{folio}else if not final{fmt(volume,s:10.5pt,f:zh-fangsong)}else{[]})
      v(5pt);line-rule(th:.63pt)
    }
  }
  let foot={
    if get("received")!="" or get("accepted_date")!=""{
      clear([#if get("received")!=""{[收稿日期: #get("received").]} #if get("accepted_date")!=""{[录用日期: #get("accepted_date").]}])
    }
    if visible and get("funding")!=""{clear([基金项目: #get("funding").])}
    if visible and get("editor")!=""{clear([责任编委: #get("editor").])}
    let mail=aa.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
    if mail.len()>0{clear([#super[†] 通信作者. E-mail: #mail.map(a=>link("mailto:"+a.email,a.email)).join(", ").])}
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(x:20mm,top:23mm,bottom:17mm),
    header:header,header-ascent:4mm,footer:none)
  set columns(gutter:21pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.9pt,spacing:5.9pt)
  let front={
    v(8pt)
    ctr({set par(leading:8pt);fmt(meta.title,s:18pt,f:zh-sans,w:"bold")})
    if aa.len()>0{v(7pt);people()}
    v(10pt)
    pad(x:10mm,{
      if "abstract" in slots{
        clear({set par(leading:4pt,justify:true);fmt([#strong[摘 要:] #slots.abstract],s:9pt,f:zh-fangsong)})
        v(3pt)
      }
      if meta.keywords_list.len()>0{clear(fmt([#strong[关键词:] #meta.keywords_list.join("；")],s:9pt,f:zh-fangsong));v(3pt)}
      if get("clc")!="" or get("article_code")!=""{
        clear(fmt([#if get("clc")!=""{[#strong[中图分类号:] #get("clc")]}#h(2em)#if get("article_code")!=""{[#strong[文献标志码:] #get("article_code")]}],s:9pt))
      }
      if get("doi")!=""{clear(fmt([#strong[DOI:] #get("doi")],s:9pt,f:latin-serif))}
      if visible and get("cite_as")!=""{clear(fmt([#strong[引用格式:] #get("cite_as")],s:9pt))}
      if get("title_en")!=""{v(11pt);clear({set par(leading:6pt);fmt(get("title_en"),s:14pt,f:latin-serif,w:"bold")})}
      if aa.any(a=>name(a,true)!=""){v(6pt);people(en:true)}
      if "abstract-en" in slots{
        v(7pt);clear({set par(leading:5pt,justify:true);fmt([#strong[Abstract:] #slots.at("abstract-en")],s:9pt,f:latin-serif)})
      }
      if meta.keywords_en_list.len()>0{v(4pt);clear(fmt([#strong[Keywords:] #meta.keywords_en_list.join("; ")],s:9pt,f:latin-serif))}
    })
    v(8pt)
  }
  context{
    if measure(front,width:170mm).height>610pt{set page(columns:1);front}
    else{place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))}
  }
  set footnote.entry(indent:1em,gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:face,size:8pt)
  if foot!=[]{box(width:0pt,hide(footnote(numbering:_=>[],foot)))}
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    (str(nums.first() - 1),..nums.slice(1).map(str)).join(".")
  })
  show heading:h=>{
    let size=(12pt,10.5pt,10.5pt).at(h.level - 1,default:10pt)
    let style=if h.level<=2{zh-sans}else{face}
    block(sticky:true,above:8pt,below:5pt,clear(fmt(h,s:size,f:style,w:"bold")))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(font:face,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.caption:set align(center)
  show figure.where(kind:image,placement:none):set block(below:13pt)
  set table(stroke:none,inset:(x:2pt,y:3pt),align:center+horizon)
  show table:set text(font:face,size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.9pt))
    }else{t}
  }
  show raw:set text(font:mono-stack,size:8pt)
  let kinds=(theorem:"定理",lemma:"引理",definition:"定义",proof:"证明",example:"例",proposition:"命题",algorithm:"算法",remark:"注")
  show figure:f=>{
    if f.kind not in kinds.keys(){f}else{
      let word=upper(f.kind.first())+f.kind.slice(1)
      show text.where(text:word):_=>kinds.at(f.kind)
      f
    }
  }
  slots.body
  if slots.bibliography not in (none,[]){
    block(sticky:true,above:10pt,below:5pt,clear(fmt([参考文献],s:10.5pt,f:zh-sans,w:"bold")))
    show block:b=>[#linebreak() (#b.body)];render-bib(slots.bibliography,size:9pt,leading:3pt,entry-spacing:2pt,hanging-indent:16pt)
  }
  if "appendix" in slots{
    block(sticky:true,above:8pt,below:4pt,clear(fmt([附录],s:10.5pt,f:zh-sans,w:"bold")))
    {set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
  }
  if visible and "acknowledgements" in slots{
    v(6pt);clear(fmt([#strong[致谢:] #slots.acknowledgements],s:9pt,f:zh-fangsong))
  }
  if visible and "biography" in slots{
    v(6pt);clear(fmt([作者简介],s:10.5pt,f:zh-sans,w:"bold"));v(4pt);slots.biography
  }
}
