#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else if ns.len()==4{"（"+str(n)+"）"}
    else{circ(n)}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:16.2pt,below:16.2pt,sticky:true,{
    set par(first-line-indent:0pt,leading:7.5pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(left,text(font:zh-serif,size:if it.level==1{12pt}else{10.5pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  let native=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if l.dest in native{l.body}else{l}
  let end-counter=counter("cc-endnotes")
  let anchor(n)=label("cc-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),circ(n)))
      [#metadata((n:n,body:f.body)) <cc-endnote>]
    }
  }
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{note-mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==par{par(render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  block(width:100%,below:12pt,sticky:true,
    align(center,plain(text(font:zh-strong,size:18pt,weight:"bold",meta.title))))
  if named and authors.len()>0{
    block(width:100%,below:10pt,align(center,plain(text(font:zh-serif,size:12pt,authors.map(a=>a.name).join("　")))))
  }
  if named and (ok(people) or ok(get("author_bio")) or ok(get("funding"))){
    place(bottom,float:true,clearance:12pt,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt)
      line(length:28%,stroke:.4pt)
      if ok(people) or ok(get("author_bio")){[作者简介：#people#if ok(get("author_bio")){[；#get("author_bio")]}];parbreak()}
      if ok(get("funding")){[基金项目：#get("funding")]}
    })
  }
  if "abstract" in slots or meta.keywords_list.len()>0{
    block(width:100%,above:8pt,below:12pt,{
      set text(size:11pt,font:zh-serif)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      if "abstract" in slots{[#text(font:zh-strong)[内容提要：]#slots.abstract];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")]}
    })
  }
  if ok(get("clc")) or ok(get("document_code")){
    block(width:100%,below:12pt,{set text(size:10pt);set par(first-line-indent:0pt)
      if ok(get("clc")){[［中图分类号］#get("clc")];h(2em)}
      if ok(get("document_code")){[［文献标识码］#get("document_code")]}
    })
  }
  render-endnotes(slots.body)
  if "appendix" in slots{{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        render-endnotes(run.join())
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if named and "acknowledgements" in slots{heading(numbering:none)[致谢];render-endnotes(slots.acknowledgements)}
  context{
    let notes=query(<cc-endnote>)
    if notes.len()>0{
      block(width:100%,sticky:true,above:12pt,below:6pt,text(font:zh-strong,size:10.5pt)[注释：])
      set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),circ(n)) #h(.35em)#e.value.body]
        parbreak()
      }
    }
  }
  let manual=slots.at("bib_manual",default:none)
  if ok(manual){
    block(width:100%,sticky:true,above:12pt,below:6pt,text(font:zh-strong,size:10.5pt)[参考文献：])
    render-bib(manual,size:10pt,leading:5pt)
  }
  if named and ok(get("contact")){
    block(width:100%,above:12pt,{set text(size:10pt);set par(first-line-indent:0pt);[联系方式：#get("contact")]})
  }
}
