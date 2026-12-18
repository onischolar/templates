#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let cn=zh-serif+latin-serif
  let center-line(b,font:cn,size:12pt,w:"regular",lead:6pt)=align(center,block(width:100%,sticky:true,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:0pt,justify:false)
    b
  }))
  let parts(s)=s.split(regex("[;；\\n]\\s*")).filter(x=>x!="")
  let registry=meta.at("affiliations",default:()).filter(a=>not repr(a).starts-with("\""))
  let registered=registry.map(a=>a.name)
  let normalize-units(s)={
    if s==""{()}
    else if s in registered{(s,)}
    else{
      let first=registered.sorted(key:u=>0-u.len()).find(u=>s.starts-with(u+", "))
      if first==none{parts(s)}else{(first,)+normalize-units(s.slice(first.len()+2))}
    }
  }
  let a-units(a)=normalize-units(a.at("affiliation",default:""))
  let units=authors.map(a-units).flatten().dedup()
  let tag(i)=str(i+1)+")"
  let people(en:false)={
    let ns=authors.filter(a=>not en or a.at("name_en",default:"")!="")
    if ns.len()>0{
      center-line(ns.map(a=>{
        let ids=a-units(a).dedup().map(u=>tag(units.position(x=>x==u)))
        let markers=(if a.at("equal_contribution",default:false)==true{"#"}else{""})+(if a.at("corresponding",default:false)==true{"†"}else{""})
        let name=if en{a.name_en}else{a.name}
        [#name#if ids.len()>0 or markers!=""{super(ids.join()+markers)}]
      }).join([　　]),font:if en{latin-serif}else{zh-fangsong+latin-serif},size:if en{12pt}else{14pt})
      v(5pt)
      for (i,u) in units.enumerate(){
        let shown=if en{
          let vals=ns.map(a=>{
            let k=a-units(a).position(x=>x==u)
            if k!=none{parts(a.at("affiliation_en",default:"")).at(k,default:"")}else{""}
          }).filter(v=>v!="")
          let loc=registry.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"")!="")
          if loc==none{vals.at(0,default:"")}else{loc.name_en}
        }else{u}
        if shown!=""{center-line(if en{[#tag(i) (#shown)]}else{[#tag(i)（#shown）]},font:if en{latin-serif}else{cn},size:if en{10pt}else{12pt})}
      }
    }
  }
  let fund(en)=if meta.is_blind{""}else{get(if en{"funding_en"}else{"funding"})}
  let contact()={
    let a=authors.find(x=>x.at("corresponding",default:false)==true and x.at("email",default:"")!="")
    if a!=none{block(width:100%,{set par(first-line-indent:0pt);text(size:10.5pt)[通信作者：#a.name，#link("mailto:"+a.email,a.email)]})}
  }
  let funds()=if fund(false)!="" or fund(true)!=""{
    footnote(numbering:_=>"*",{
      if fund(false)!=""{[基金项目：#fund(false)];if fund(true)!=""{linebreak()}}
      if fund(true)!=""{[Funding: #fund(true)]}
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm)
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set heading(numbering:(..args)=>{
    let a=args.pos();let n=a.at(0,default:1)-1
    if a.len()==1 and n==0{[]}
    else if a.len()>=4{numbering("（1）",a.last())}
    else{(str(n),..a.slice(1).map(str)).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):set text(font:zh-fangsong+latin-serif,size:14pt)
  show heading.where(level:2):set text(font:zh-sans+latin-serif,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai+latin-serif)
  show heading.where(level:4):set text(font:zh-sans+latin-serif,size:10.5pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure.caption(separator:h(.55em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{
        context center-line([Fig. #f.caption.counter.display(f.numbering). #b.body],font:latin-serif)
      }
    }else{b}
    block(above:9pt,below:9pt,f)
  }
  show figure:f=>if f.kind in ("theorem","proof","algorithm","lemma","definition"){block(above:8pt,below:8pt,f)}else{f}
  set table(stroke:none,inset:(x:3pt,y:4pt),align:center)
  show table:set par(first-line-indent:0pt,leading:5pt)
  show figure.where(kind:table):f=>context{
    let c=f.body.at("children",default:())
    let n=if f.caption==none{[]}else{f.caption.counter.display(f.numbering)}
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
        block(breakable:true,table(columns:t.columns,align:t.align,
          table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.8pt)))
      }else{t}
    }
    block(breakable:true,above:8pt,below:8pt,if f.caption!=none and c.len()==2 and c.first().func()==table{
      f.caption
      {set figure.caption(position:top);show block.where(above:.35em):b=>if b.body.func()!=align{
        center-line([Table #n. #b.body],font:latin-serif)
      };c.last()}
      v(4pt);c.first()
      {set figure.caption(position:top);show block:b=>if b.body.func()==align{b};c.last()}
    }else{f})
  }
  center-line([#meta.title#funds()],font:zh-sans+latin-serif,size:16pt,w:"bold",lead:8pt)
  if fund(false)!="" or fund(true)!=""{counter(footnote).update(0)}
  if authors.len()>0{v(8pt);people()}
  if "abstract" in slots{
    v(11pt);center-line([摘 要],w:"bold");v(3pt)
    block(width:100%,{set par(leading:7.5pt,spacing:7.5pt);slots.abstract})
  }
  if "graphical-abstract" in slots{v(4pt);slots.at("graphical-abstract")}
  if meta.keywords_list.len()>0{
    v(6pt);block(width:100%,{set par(first-line-indent:0pt,leading:6pt);[#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("，")]})
  }
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(10pt)
    set text(font:latin-serif,size:12pt,lang:"en")
    if get("title_en")!=""{center-line(get("title_en"),font:latin-serif,size:17pt,w:"bold",lead:8pt)}
    v(7pt);people(en:true)
    if "abstract-en" in slots{
      v(9pt);center-line([Abstract],font:latin-serif,size:10pt,w:"bold");v(3pt)
      slots.at("abstract-en")
    }
    if meta.keywords_en_list.len()>0{
      v(6pt);block(width:100%,{set par(first-line-indent:0pt,leading:6pt);[*Keywords:* #meta.keywords_en_list.join(", ")]})
    }
    if not meta.is_blind and get("biography")!=""{text(size:10.5pt)[作者简介：#get("biography")]}

  }

  contact();v(10pt)
  let body=slots.body.at("children",default:(slots.body,))
  let is-top(h)=h.func()==heading and h.depth==1
  let is-ap(h)=is-top(h) and (h.body==[附录] or regex("^附录[:： ]") in h.body.at("text",default:""))
  let cut=body.position(is-ap)
  if cut==none{slots.body}else{body.slice(0,cut).join()}
  if not meta.is_blind and "acknowledgements" in slots{v(8pt);slots.acknowledgements}
  if cut!=none or "appendix" in slots{
    let ap=(if cut==none{[]}else{body.slice(cut).join()})+slots.at("appendix",default:[])
    let items=ap.at("children",default:(ap,))
    let material(x)=repr(x)!="[]" and repr(x.func()) not in ("space","context","parbreak","linebreak")
    let first-material=items.position(material)
    let splits=items.enumerate().filter(((i,h))=>first-material!=none and i>first-material and is-top(h)).map(q=>q.first())+(items.len(),)
    counter(heading).update(0);set heading(numbering:"A.1")
    for (i,e) in splits.enumerate(){
      let first=if i==0{0}else{splits.at(i - 1)}
      let piece=items.slice(first,e)
      let mark=numbering("A",i + 1)
      let num(n)=mark+str(n)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0);counter(figure.where(kind:"algorithm")).update(0)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show figure.where(kind:"algorithm"):set figure(numbering:num)
      set math.equation(numbering:n=>[(#num(n))])
      show heading.where(level:1):h=>{
        let plain=h.body.at("text",default:"")
        let title=if plain=="附录"{[]}else{show regex("^附录[:： ]*"):_=>[];h.body}
        [附录 #mark#if title!=[]{[　#title]}]
      }
      if not piece.any(is-top){heading([附录])};piece.join()
    }
  }
  if slots.at("bib_entries",default:()).len()>0 and slots.bibliography!=none{
    v(9pt);heading(numbering:none,level:2)[参考文献]
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:5.1pt,{
        set text(font:latin-serif+zh-serif,size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5.1pt,spacing:5.1pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}
        else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
}
