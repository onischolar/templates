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
  let cn=latin-serif+zh-serif
  let sans=zh-strong
  let fang=zh-fangsong
  let kai=zh-kai
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let named=records.filter(r=>not repr(r).starts-with("\""))
  let known=records.map(r=>if repr(r).starts-with("\""){r}else{r.name})
  let units-of(s)={
    if s==""{()}else if s in known{(s,)}else{
      let prefix=known.sorted(key:u=>0-u.len()).find(u=>s.starts-with(u+", "))
      if prefix==none{s.split(regex("[；;\\n]\\s*")).filter(u=>u!="")}else{(prefix,)+units-of(s.slice(prefix.len()+2))}
    }
  }
  let belongs(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(belongs).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false)==true)
  let name-key(en)=if en{"name_en"}else{"name"}
  let n-stars(a)=if a in contacts{(("*",)*(contacts.position(b=>a==b)+1)).join()}else{""}
  let field(body,size:10.5pt,font:cn,weight:"regular",side:left,leading:4pt,sticky:false)=block(width:100%,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt,overhang:false)
    set align(side);set par(first-line-indent:0pt,spacing:leading,leading:leading,justify:false)
    body
  })
  let centered(body,size:10.5pt,font:cn,weight:"regular",sticky:false)=field(body,size:size,font:font,weight:weight,side:center,sticky:sticky)
  let authors-and-units(en:false)={
    let visible=authors.filter(a=>a.at(name-key(en),default:"")!="")
    if visible.len()>0{
      centered(visible.map(a=>{
        let ids=if units.len()>1{belongs(a).map(u=>str(units.position(t=>t==u)+1)).join(",")}else{""}
        let m=ids+n-stars(a)
        [#a.at(name-key(en))#if m!=""{super(m)}]
      }).join(if en{[, ]}else{[，]}),size:if en{10.5pt}else{14pt},font:if en{latin-serif}else{kai},sticky:true)
      v(4pt)
      for (i,u) in units.enumerate(){
        let reg=named.find(r=>r.name==u and r.at("name_en",default:"")!="")
        let alt=visible.map(a=>a.at("affiliation_list",default:()).filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")).find(x=>x not in (none,""))
        let line=if not en{u}else if reg!=none{reg.name_en}else if alt!=none{alt}else{""}
        if line!=""{centered([#if units.len()>1{[#(i+1).#h(.25em)]}#line],size:9pt,font:if en{latin-serif}else{fang})}
      }
    }
  }
  let width=470.6pt
  let title-en=get("title_en")
  let header-text=context{
    set text(font:cn,size:9pt);set par(first-line-indent:0pt,spacing:0pt)
    if here().page()==1{
      grid(columns:(1fr,1fr),align:(left,right),
        [#text(font:sans,size:13pt)[航 空 学 报]#linebreak()Acta Aeronautica et Astronautica Sinica],
        [#get("issue_date_en")#if get("volume")!=""{[ Vol. #get("volume")]}#if get("issue")!=""{[ No. #get("issue")]}#linebreak()ISSN 1000-6893　CN 11-1929/V])
    }else{align(center,[航 空 学 报])}
  }
  let footer-text=context{
    if get("page_id")!=""{set text(font:latin-serif,size:9pt);align(center,[#get("page_id")-#here().page()])}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:73.7pt,right:51.05pt,top:85.05pt,bottom:85.05pt),header:header-text,footer:footer-text,header-ascent:5mm)
  set columns(gutter:22.7pt)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  show regex("[!-~]{39,}"):it=>it.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let front={
    v(24.65pt)
    field(meta.title,size:18pt,font:cn,weight:"bold",sticky:true)
    if authors.len()>0{v(10pt);authors-and-units()}
    if "abstract" in slots{v(6pt);field([#strong[摘  要：]#slots.abstract],size:9pt,leading:6pt)}
    if meta.keywords_list.len()>0{v(6pt);field([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,leading:6pt)}
    if get("clc")!="" or get("doc_code")!="" or get("article_number")!=""{
      v(6pt)
      field((("clc","中图分类号："),("doc_code","文献标识码："),("article_number","文章编号：")).filter(x=>get(x.first())!="").map(x=>[#strong(x.last())#get(x.first())]).join(h(1em)),size:9pt)
    }
    v(12pt)
  }
  let first-meta={
    for (k,label) in (("received","收稿日期："),("revised","退修日期：")){
      if get(k)!=""{field([#label#get(k)],size:8pt)}
    }
    if not blind{
      let mails=contacts.filter(a=>a.at("email",default:"")!="")
      if mails.len()>0{field([通信作者：#mails.map(a=>link("mailto:"+a.email,a.email)).join([; ])],size:8pt)}
      if get("funding")!=""{field([基金项目：#get("funding")],size:8pt)}
      if get("funding_en")!=""{field([Foundation items: #get("funding_en")],size:8pt)}
    }
  }
  context{
    if measure(front,width:width).height>480pt{set page(columns:1);front}
    else{place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))}
    if first-meta!=[]{place(bottom,scope:"parent",float:true,clearance:5pt,block(width:100%,{line(length:42mm,stroke:.5pt);first-meta}))}
  }
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    if p.first()==1{[]}else{numbering("1.1",p.first()-1,..p.slice(1))}
  })
  show heading:set text(font:sans,size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:11.2pt,below:11.2pt)
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:4pt); show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em)); show figure.caption:set align(center)
  show figure.caption:set text(font:kai,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.5pt,spacing:0pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let lead=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if lead.starts-with("("){b}else{context centered([Fig. #f.caption.counter.display(f.numbering)#h(.65em)#b.body],font:latin-serif,size:9pt)}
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
        {show block.where(above:.35em):b=>if b.body.func()!=align{centered([Table #n#h(.65em)#b.body],font:latin-serif,size:9pt)};children.last()}
        v(3pt);children.first()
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
    show text.where(text:word):it=>kinds.at(f.kind)
    set text(font:cn,size:if f.kind=="algorithm"{9pt}else{10.5pt})
    if f.kind=="algorithm"{show line:l=>block(above:2pt,below:2pt,l);block(above:6pt,below:5pt,f)}
    else if f.kind=="proof"{block(above:4pt,below:5pt,f)}else{f}
  }
  slots.body
  if not blind and "acknowledgements" in slots{
    v(10.5pt);field([致  谢],size:10.5pt,font:sans,sticky:true);slots.acknowledgements
  }
  if slots.bibliography!=none{
    v(8.5pt);centered([参  考  文  献],size:10.5pt,font:sans,sticky:true)
    v(8.5pt)
    show block:b=>if b.body!=[]{[#linebreak()#b.body]}
    render-bib(slots.bibliography,size:9pt,leading:6.7pt,entry-spacing:0pt,hanging-indent:18pt)
  }
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):u=>context{
      counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      let p=counter(heading).at(u.location()).first()
      field([附录#numbering("A",p)#h(.6em)#u.body],size:10.5pt,font:sans,sticky:true)
    }
    let appendix-number(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    show figure.where(kind:image):set figure(numbering:appendix-number)
    show figure.where(kind:table):set figure(numbering:appendix-number)
    slots.appendix
  }
  let english={
    if title-en!=""{field(title-en,size:14pt,font:latin-serif,weight:"bold",sticky:true)}
    if authors.len()>0{v(6pt);authors-and-units(en:true)}
    if "abstract-en" in slots{v(6pt);field([#strong[Abstract: ]#slots.at("abstract-en")],font:latin-serif,size:9pt,leading:6pt)}
    if meta.keywords_en_list.len()>0{v(6pt);field([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,leading:6pt)}
  }
  if english!=[]{
    context{
      if measure(english,width:width).height>385pt{set page(columns:1);english}
      else{place(bottom,scope:"parent",float:true,clearance:12pt,block(width:100%,english))}
    }
  }
}
