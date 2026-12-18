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
  let tag(i)=str(i+1)
  let people(en:false)={
    let ns=authors.filter(a=>not en or a.at("name_en",default:"")!="")
    if ns.len()>0{
      center-line(ns.map(a=>{
        let ids=a-units(a).dedup().map(u=>tag(units.position(x=>x==u)))
        let markers=if a.at("corresponding",default:false)==true{"*"}else{""}
        let name=if en{a.name_en}else{a.name}
        [#name#if ids.len()>0 or markers!=""{super(ids.join(",")+markers)}]
      }).join(if en{[, ]}else{[，]}),font:if en{latin-serif}else{cn},size:12pt)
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
        if shown!=""{center-line(if en{[#tag(i) #shown]}else{[#tag(i) #shown]},font:if en{latin-serif}else{cn},size:12pt)}
      }
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:76pt,bottom:65pt),numbering:(..nums)=>text(font:latin-sans,size:9pt,str(nums.pos().first())),number-align:center,footer-descent:3pt)
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:11.4pt,spacing:11.4pt,justify:true)
  set par.line(numbering:n=>text(font:latin-sans,size:10.5pt,str(n)),number-clearance:15pt,numbering-scope:"document")
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{str(a.first()-1)}else if a.len()==4{numbering("（1）",a.last())}else if a.len()>=5{numbering("①",a.last())}else{(str(a.first()-1),..a.slice(1).map(str)).join(".")}})
  show heading:set text(font:cn,size:12pt,weight:"regular")
  show heading:set par(leading:11.4pt,spacing:11.4pt)
  show heading:set block(sticky:true,above:11.4pt,below:11.4pt)
  show heading.where(level:4):set block(inset:(left:21pt))
  set enum(numbering:"（1）")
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
  let head-slot(k,l,size:12pt)=if k in slots{
    block(width:100%,{set text(size:size);set par(first-line-indent:0pt,leading:23.4pt - size,spacing:23.4pt - size);[#l#h(1em)#slots.at(k)]})
  }
  let keywords(a,l)=if a.len()>0{block(width:100%,[#l#h(1em)#a.join("；")])}
  if not meta.is_blind{for key in ("cite_as","cite_as_en"){if get(key)!=""{block(width:100%,get(key))}}}
  center-line(meta.title,lead:11.4pt)
  if authors.len()>0{people()}
  head-slot("abstract",[摘要],size:10.5pt)
  keywords(meta.keywords_list,[关键词])
  if get("title_en")!=""{center-line(get("title_en"),font:latin-serif,lead:11.4pt)}
  if authors.len()>0{people(en:true)}
  head-slot("abstract-en",[Abstract])
  keywords(meta.at("keywords_en_list",default:()),[Keywords])
  if not meta.is_blind{
    let entries=(("基金项目",get("funding")),("第一作者简介",get("author_bio")),("通信作者简介",get("corresponding_bio"))).filter(t=>t.last()!="")
    if entries.len()>0{footnote(numbering:"*",entries.map(t=>[#t.first()：#t.last()]).join(linebreak()))}
  }
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  slots.at("body",default:[])
  if not meta.is_blind and "acknowledgements" in slots{
    heading(numbering:none,outlined:false)[致谢]
    slots.acknowledgements
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0{
    heading(numbering:none,outlined:false)[参考文献]
    {
      set text(size:10.5pt)
      set par(leading:8.1pt,spacing:8.1pt,first-line-indent:(amount:21pt,all:true))
      for e in bib{block(width:100%,{if e.target!=none{[#metadata(none)#label(e.target)]};e.body})}
    }
  }
  if "appendix" in slots{
    heading(numbering:none,outlined:false)[附录]
    slots.appendix
  }
}
