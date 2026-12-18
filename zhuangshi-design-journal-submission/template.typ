#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let a=if meta.is_blind{()}else{meta.authors}
  let aff=a.map(author=>{
    let s=author.at("affiliation",default:"")
    let list=meta.at("affiliations",default:())
    let names=list.map(x=>x.name)
    if s in names{s}else{
      let first=names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", ") or s.starts-with(x+"；") or s.starts-with(x+";"))
      if first==none{s.split(regex("[;；]")).first()}else{first}
    }
  })
  let unique=aff.filter(x=>x!="").dedup()
  let cn=zh-serif+latin-serif
  let c=counter("zhuangshi-endnote")
  let anchor(i)=label("zhuangshi-note-"+str(i))
  let marker(i)=[\[#i\]]
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:26mm,y:24mm))
  set text(font:cn,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans+latin-serif,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:9pt,below:6pt,sticky:true)
  let nested(b)={
    if b.func()==footnote{(b.body,)+nested(b.body)}
    else if "children" in b.fields(){b.children.map(nested).flatten()}
    else if "body" in b.fields(){nested(b.body)}
    else{()}
  }
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  show footnote:n=>{
    let records=(n.body,)+nested(n.body)
    c.step()
    context {
      let i=c.get().first()
      super(link(anchor(i),marker(i)))
    }
    for b in records{[#metadata(b)<zhuangshi-notes>]}
    for _ in range(1,records.len()){c.step()}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,inset:(x:3pt,y:4pt),align:center)
  show table:t=>{
    set par(first-line-indent:0pt,leading:5pt)
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.4pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt)))
    }else{t}
  }
  let centered(b,size:12pt,font:cn,weight:"regular")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(font:font,size:size,weight:weight,b)
  }))
  centered(meta.title,size:17pt,font:zh-sans+latin-serif,weight:"bold")
  if get("title_en")!=""{v(4pt);centered(get("title_en"),size:13pt,font:latin-serif)}
  if a.len()>0{
    v(6pt)
    centered(a.enumerate().map(((i,x))=>{
      let unit=aff.at(i)
      [#x.name#if unique.len()>1 and unit!=""{super(str(unique.position(y=>y==unit)+1))}]
    }).join([　]))
    for (i,u) in unique.enumerate(){centered([#if unique.len()>1{[#(i+1) ]}#u],size:10.5pt)}
    let contacts=a.map(x=>x.at("email",default:"")).filter(x=>x!="").dedup()
    if contacts.len()>0{centered(contacts.map(x=>link("mailto:"+x,x)).join([；]),size:10.5pt)}
    if get("author_details")!=""{centered(get("author_details"),size:10.5pt)}
  }
  if "abstract" in slots{
    v(8pt);block(width:100%,{set text(size:10.5pt);set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt);[#strong[摘要：]#slots.abstract]})
  }
  if meta.keywords_list.len()>0{block(width:100%,{set text(size:10.5pt);set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
  if "abstract-en" in slots{block(width:100%,{set text(size:10.5pt,font:latin-serif);set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt);[#strong[Abstract: ]#slots.at("abstract-en")]})}
  if meta.at("keywords_en_list", default:()).len()>0{block(width:100%,{set text(size:10.5pt,font:latin-serif);set par(first-line-indent:0pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]})}
  if "graphical-abstract" in slots{slots.at("graphical-abstract")}
  slots.at("body",default:[])
  if "appendix" in slots{heading(numbering:none,outlined:false)[附录];slots.appendix}
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none,outlined:false)[致谢];slots.acknowledgements}
  context {
    let notes=query(<zhuangshi-notes>)
    if notes.len()>0{
      heading(numbering:none,outlined:false)[注释]
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5.25pt,spacing:5.25pt)
      let note-targets=notes.map(n=>{
        let b=n.value
        let cl=b.at("children",default:()).find(x=>x.func()==link)
        if b.func()==link{b.dest}else if cl!=none{cl.dest}else{none}
      })
      for e in slots.at("bib_entries",default:()){
        if e.target!=none and label(e.target) not in note-targets{[#metadata(none)#label(e.target)]}
      }
      for (i,n) in notes.enumerate(){
        let prior=note-targets.slice(0,i)
        let dest=note-targets.at(i)
        block(width:100%,{
          show footnote:x=>{
            let next=notes.slice(i+1).position(t=>t.value==x.body)
            if next!=none{super(link(anchor(i+next+2),marker(i+next+2)))}
          }
          if dest!=none and dest not in prior and repr(dest).starts-with("<oni-ref-"){[#metadata(none)#dest]}
          [#metadata(none)#anchor(i+1)#marker(i+1) #n.value]
        })
      }
    }
  }
  if "further-reading" in slots and slots.at("further-reading")!=[]{
    heading(numbering:none,outlined:false)[参考文献]
    set text(size:10.5pt)
    set par(first-line-indent:0pt,hanging-indent:2em,leading:5.25pt,spacing:5.25pt)
    slots.at("further-reading")
  }
}
