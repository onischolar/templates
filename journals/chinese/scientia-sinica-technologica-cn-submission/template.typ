#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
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
  let registry=meta.at("affiliations",default:()); let localized=registry.filter(a=>not repr(a).starts-with("\""))
  let had=registry.map(a=>if repr(a).starts-with("\""){a}else{a.at("name",default:"")}).filter(x=>x!="")
  let split-units(s)={
    if s==""{()}
    else if s in had{(s,)}
    else {
      let first=had.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if first==none{s.split("\n").filter(x=>x!="")}else{(first,)+split-units(s.slice(first.len() + 2))}
    }
  }
  let blocks(a)=split-units(a.at("affiliation",default:""))
  let units=authors.map(blocks).flatten().dedup()
  let face=zh-serif; let fmt(c,s:10.5pt,f:face,w:"regular")=text([#c],size:s,font:f,weight:w)
  let clear(body)=block(width:100%,{set par(first-line-indent:0pt,spacing:0pt);body})
  let ctr(c,s:9pt)=align(center,clear(fmt(c,s:s)))
  let cn=[中国科学: 技术科学]; let bg=luma(202)
  let line-rule(th:.6pt)=line(length:100%,stroke:th)
  let official="https://tech.scichina.com"
  let shown=t=>if t==""{meta.title}else{t}
  let initials(i,en)=if en{str(i + 1)}else if i < 20{str.from-unicode(9312 + i)}else{str(i+1)}
  let ma=authors.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  let people(en:false)={
    let key=if en{"name_en"}else{"name"}
    let names=authors.filter(a=>a.at(key,default:"")!="")
    if names.len()>0{
      let parts=names.map(a=>{
        let indices=blocks(a).map(u=>initials(units.position(w=>w==u),en))
        let mark=indices.join(if en{","}else{""})
        fmt([#a.at(key)#if mark!="" or (not en and a.at("corresponding",default:false)==true){super(mark+(if not en and a.at("corresponding",default:false)==true{"*"}else{""}))}],
          s:if en{12pt}else{14pt},f:if en{latin-serif}else{zh-kai})
      })
      clear({
        set par(leading:7pt)
        if en and parts.len()>1{parts.slice(0,-1).join([, ])+[ & ]+parts.last()}else{parts.join([, ])}
      })
      v(4pt)
      for (i,u) in units.enumerate(){
        let entry=if en{
          let reg=localized.find(a=>a.at("name",default:"")==u and a.at("name_en",default:"")!="")
          let own=names.find(a=>blocks(a)==(u,) and a.at("affiliation_en",default:"")!="")
          if reg!=none{reg.name_en}else if own!=none{own.affiliation_en}else{""}
        }else{u}
        if entry!=""{
          clear(fmt([#if en{super(initials(i,en))}else{initials(i,en)}#h(.4em)#entry],s:8pt,f:if en{latin-serif}else{face}))
          v(2pt)
        }
      }
      if not en and ma.len()>0{clear(fmt([#text("*") E-mail: #ma.map(a=>link("mailto:"+a.email,a.email)).join(", ")],s:8pt))}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header=context{
    let p=here().page()
    if p>1{
      let short=shown(get("short_title"));let abbr=if short.clusters().len()>48{short.clusters().slice(0,36).join("")+[……]}else{short}
      if calc.even(p){
        let identity=if authors.len()>0{authors.first().name+(if authors.len()>1{"等: "}else{": "})}else{""}
        clear(fmt([#identity#abbr],s:8pt))
      }else{align(right,fmt([#cn #h(.5em)#get("published_meta")],s:8pt))}
      v(3pt);line-rule(th:.4pt)
    }
  }
  let footer=context{
    let p=here().page()
    if p>1{
      align(if calc.even(p){left}else{right},fmt(counter(page).display(),s:9pt,f:latin-serif))
    }else{align(right,fmt([www.scichina.com],s:8pt,f:latin-serif))}
  }
  set page(paper:"a4",columns:2,margin:(x:56.7pt,top:92pt,bottom:60pt),header:header,header-ascent:9mm,footer:footer,footer-descent:7mm)
  set columns(gutter:20pt)
  set text(font:face,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4pt,spacing:4pt)
  let front={
    grid(columns:(1fr,1fr,auto),column-gutter:9pt,
      fmt(cn,s:9pt),align(center,fmt(get("published_meta"),s:8pt)),
      align(right,fmt([《中国科学》杂志社],s:9pt)))
    v(3pt);line-rule(th:.7pt);v(3pt)
    grid(columns:(1fr,1fr,auto),column-gutter:9pt,
      fmt([SCIENTIA SINICA Technologica],s:9pt,f:latin-serif),
      align(center,link(official,fmt([tech.scichina.com],s:8pt,f:latin-serif))),
      align(right,fmt([SCIENCE CHINA PRESS],s:8pt,f:latin-serif)))
    v(16pt)
    if get("article_type")!=""{
      clear(box(fill:bg,inset:(x:12pt,y:3pt),fmt(get("article_type"),s:9pt,f:zh-sans)))
      v(11pt)
    }
    if get("special_topic")!=""{clear(fmt(get("special_topic"),s:10pt,f:zh-sans));v(7pt)}
    clear({set par(leading:8pt);fmt(meta.title,s:22pt,w:"bold")})
    if authors.len()>0{v(12pt);people()}
    if get("received_meta")!=""{v(7pt);clear(fmt(get("received_meta"),s:8pt))}
    if not blind and get("funding")!=""{v(4pt);clear(fmt(get("funding"),s:8pt))}
    if "abstract" in slots or meta.keywords_list.len()>0{
      v(17pt);line-rule(th:.5pt);v(5pt)
      if "abstract" in slots{
        block(width:100%,{
          set par(first-line-indent:0pt,leading:5pt,justify:true)
          [#strong[摘要] #h(.8em) #slots.abstract]
        })
      }
      if meta.keywords_list.len()>0{v(4pt);clear([#strong[关键词] #h(.8em) #meta.keywords_list.join(", ")])}
      v(5pt);line-rule(th:.5pt)
    }
    v(12pt)
  }
  context{
    if measure(front,width:482pt).height>560pt{
      set page(columns:1);front
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
    }
  }
  set heading(numbering:"1.1")
  show heading:k=>{
    let size=(12pt,10.5pt,10pt).at(k.level - 1,default:10pt)
    let w=if k.level<=2{"bold"}else{"regular"}
    block(sticky:true,above:if k.level==1{9pt}else{6pt},below:if k.level==1{7pt}else{4pt},clear(fmt(k,s:size,f:if k.level>=3{zh-fangsong}else{face},w:w)))
  }
  set footnote.entry(indent:1em,gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:face,size:8pt)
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
  let tails()={
  if not blind and "acknowledgements" in slots{
    v(13pt);block({set par(leading:4pt);fmt([#strong[致谢]#h(1em)#slots.acknowledgements],s:9.5pt,f:zh-fangsong)})
  }
  if "appendix" in slots{
    v(13pt);clear(fmt([附录],s:10pt,w:"bold"))
    set heading(numbering:"A.1");counter(heading).update(0)
    slots.appendix
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    v(12pt);clear(fmt([参考文献],s:10pt,w:"bold"));v(4pt)
    render-bib(slots.bibliography,size:8.5pt,leading:4pt,entry-spacing:2pt,hanging-indent:16pt)
  }
  if get("title_en")!="" or "abstract-en" in slots{
    v(22pt)
    if get("title_en")!=""{clear(fmt(get("title_en"),s:16pt,f:latin-serif,w:"bold"));v(9pt)}
    if authors.any(a=>a.at("name_en",default:"")!=""){people(en:true)}
    if "abstract-en" in slots{
      v(8pt);block({set text(font:latin-serif,lang:"en",size:9pt);set par(first-line-indent:0pt,leading:4pt);slots.at("abstract-en")})
    }
    if meta.keywords_en_list.len()>0{v(5pt);clear(fmt(meta.keywords_en_list.join(", "),s:9pt,f:latin-serif,w:"bold"))}
    if get("doi")!=""{v(5pt);clear(fmt([doi: #get("doi")],s:9pt,f:latin-serif))}
  }
}
  slots.body
  if (not blind and "acknowledgements" in slots) or "appendix" in slots or slots.bibliography!=none or "abstract-en" in slots{
    set page(columns:1)
    tails()
  }
}
