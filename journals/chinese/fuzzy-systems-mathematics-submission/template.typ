#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()};let correspond=authors.find(a=>a.at("corresponding",default:false)==true)
  let get(k)=meta.at(k,default:"");let val(a,k)=a.at(k,default:"")
  let centered(body)=align(center,block(breakable:true,{set par(first-line-indent:0pt);body}))
  let tag(label,body)=block(breakable:true,above:4pt,below:4pt,{
    set par(first-line-indent:0pt)
    [#strong(label)#body]
  })
  let circled= "㊀㊁㊂㊃㊄㊅㊆㊇㊈㊉".clusters()
  let arabic-circle="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  let note-number(n)=if n<=10 {circled.at(n - 1)}else{"（"+numbering("一",n)+"）"}
  let contacts = if named and authors.len()>0 {
    let people=(authors.first(),correspond).filter(a=>a!=none).dedup()
    for a in people {
      let email=val(a,"email")
      let fields=("address","postal_code","phone","fax").map(k=>val(a,k)).filter(v=>v!="")
      if fields.len()>0 or email!="" {
        [#a.name：#fields.join("；")#if email!="" { [ #link("mailto:"+email,email)] }];linebreak()
      }
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let base-margin=24mm;let fund-extra=if named {calc.max(0,calc.ceil(get("funding").clusters().len()/45)-3)*13pt}else{0pt}
  set page(paper:"a4",margin:(x:base-margin,top:base-margin,bottom:base-margin+fund-extra),numbering:"1",number-align:bottom+center,
    footer:context {
      if counter(page).get().first()==1 and named and get("funding")!="" {
        align(left,text(size:9pt)[基金项目：#get("funding")])
      }
      align(center,text(size:9pt,counter(page).display()))
    })
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt);set par(justify:true,leading:5.5pt,first-line-indent:2em,spacing:6pt)
  let hnum(..nums)={let n=nums.pos()
    if n.len()==1 {str(n.first())}
    else if n.len()==2 {n.map(str).join(".")}
    else if n.len()==3 {str(n.last())+"）"}
    else if n.len()==4 {"（"+str(n.last())+"）"}
    else {arabic-circle.at(n.last() - 1,default:"（"+str(n.last())+"）")}
  }
  set heading(numbering:hnum);set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  set footnote(numbering:note-number);show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt)
  show heading:set text(font:zh-sans,size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(sticky:true,above:7pt,below:6pt)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:2): h=>pad(left:2em,[#h])
  show heading.where(level:3): h=>pad(left:2em,[#h])
  let inline-head(h)=h.fields().at("level",default:h.fields().at("depth",default:1))==5 or (h.fields().at("level",default:h.fields().at("depth",default:1))==4 and (h.body==[] or h.body in meta.at("inline_headings",default:()).map(x=>text(x))))
  show heading.where(level:4).or(heading.where(level:5)): h=>if inline-head(h){
    context [#strong[#hnum(..counter(heading).at(h.location()))#if h.body!=[]{[ #h.body]}]]
  }else{block(sticky:true,above:7pt,below:6pt,{set par(first-line-indent:0pt);pad(left:2em,h)})}
  show figure.where(kind:image):set figure(supplement:[图])
  let parts(x)=x.at("children",default:(x,))
  show figure.where(kind:image):f=>{
    let group=parts(f.body).find(x=>x.func()==grid)
    if group!=none and f.caption!=none {
      let panels=group.children.map(cell=>{
        let raw=if cell.func()==grid.cell {cell.body}else{cell}
        let wrapped=parts(raw).find(x=>x.func()==figure and x.kind=="oni-subfigure")
        let panel=if wrapped==none {raw}else{wrapped.body}
        let content=if panel.func()==align {panel.body}else{panel}
        parts(content).filter(x=>x.func()==block and x.at("above",default:none)==.35em).map(x=>x.body)
      }).flatten()
      if panels.len()>0 {
        show grid:g=>{
          show block.where(above:.35em):it=>{
            let v=it.body.at("children",default:(it.body,)).map(x=>x.at("text",default:"")).join()
            let mark=v.match(regex("^\\([a-z]+\\)"))
            if mark!=none {text(size:9pt,mark.text)}
          }
          g
        }
        show figure.caption.where(position:bottom):c=>[#c#block(above:3pt,align(center,text(size:9pt,panels.join(h(1em)))))]
        f
      }else{f}
    }else{f}
  }
  show ref:r=>context {
    let target=query(r.target).at(0,default:none)
    if target!=none and target.func()==figure and target.kind=="oni-subfigure"{
      let parent=query(figure.where(kind:image).before(target.location())).rev().at(0,default:none)
      if parent==none {r}else{link(target.location(),[图 #counter(figure.where(kind:image)).at(parent.location()).first()#(target.numbering)(0)])}
    }else{r}
  }
  show figure.where(kind:table):set figure(supplement:[表]);show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center);show figure.caption:set text(size:10pt)
  show figure.caption.where(position:top):set block(sticky:true);show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show table:set text(size:10pt);show table:set par(first-line-indent:0pt,leading:5pt)
  set table(stroke:.5pt,align:center+horizon,inset:(x:4pt,y:3pt))
  show figure.where(kind:table):f=>{
    let token=("fuzzy-first-caption",f.location());show figure.caption.where(position:top):c=>{metadata(token);c}
    show block.where(above:.35em):b=>if b.body.func()==align and b.body.alignment==left {
      align(left,[注：#b.body.body])
    }else{b}
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let count=t.columns.len();let repeat=context {
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          if query(metadata).find(m=>m.value==token)!=none and here().page()>query(metadata).find(m=>m.value==token).location().page() {align(right,[（续）])}
          else {
            let unit=meta.at("table_units",default:(:)).at(str(n),default:"")
            if unit!="" {align(right,[（#unit）])}
          }
        }
        let empty(x)=x==none or x==[] or x==[ ] or (x.has("children") and x.children.len()==0)
        let body=t.children.slice(1).map(x=>{
          if empty(x){[—]}
          else if x.func()==table.cell and empty(x.body){table.cell([—])}
          else{x}
        })
        table(columns:(1fr,)*count,align:t.align,
          table.header(table.cell(colspan:count,stroke:none,inset:(x:0pt,top:0pt,bottom:5pt),repeat),..h.children),..body,table.hline(stroke:.5pt))
      }else{t}
    }
    f
  }
  let labels=(example:"例",proof:"证",theorem:"定理",lemma:"引理",proposition:"命题",corollary:"推论",definition:"定义",remark:"注")
  show figure:f=>{
    if f.kind in labels.keys() {
      let name=upper(f.kind.first())+f.kind.slice(1)
      if f.kind=="example" {
        let mark=context numbering("1-1",calc.max(1,counter(heading).at(f.location()).at(0,default:1)),counter(figure.where(kind:"example")).at(f.location()).first())
        show regex("^Example [0-9]+"): _=>text(font:zh-sans,weight:"bold",[例 #mark])
        pad(left:2em,f.body)
      }else{
        let label-name=labels.at(f.kind)
        show regex("^"+name): _=>text(font:zh-sans,weight:"bold",label-name)
        if f.kind=="proof" {pad(left:2em,f.body)}else{f.body}
      }
    }else{f}
  }
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="")
  let units=authors.map(a=>aff(a).map(u=>u.name)).flatten().dedup()
  let people(en:false) = {
    let n=if en {"name_en"}else{"name"}
    let u=if en {"affiliation_en"}else{"affiliation"}
    let p=authors.filter(a=>val(a,n)!="")
    if p.len()>0 {
      centered(p.map(a=>{
        let ids=aff(a).map(u=>units.position(s=>s==u.name)).dedup().filter(i=>i!=none).map(i=>str(i+1));let nm=val(a,n)
        let q=[#nm#if ids.len()>0 {super(ids.join(","))}]
        if nm.clusters().len()<=35 {box(q)}else{q}
      }).join(if en {", "}else{"，"}))
      let seq=units.enumerate().map(((i,unit))=>{
        let label=if not en{unit}else{authors.map(aff).flatten().filter(x=>x.name==unit).map(x=>x.at("name_en",default:"")).filter(x=>x!="").at(0,default:"")}
        if label!="" {[#(i+1). #label]}
      }).filter(x=>x!=none)
      if seq.len()>0 {centered(text(size:10pt,seq.join(if en {"; "}else{"；"})))}
    }
  }
  centered(text(font:zh-sans,size:17pt,weight:"bold",meta.title))
  people()
  if "abstract" in slots {tag([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  if get("clc")!="" or get("document_kind")!="" {
    tag([],[
      #if get("clc")!="" {[#strong[中图分类号：]#get("clc")]}
      #if get("document_kind")!="" {h(2em);[#strong[文献标识码：]#get("document_kind")]}
    ])
  }
  {
    set text(font:latin-serif,lang:"en")
    if get("title_en")!="" {centered(text(size:14pt,weight:"bold",get("title_en")))}
    people(en:true)
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  let run-conditional(content) = {
  let line-head(h)=h.func()==heading and h.fields().at("level",default:h.fields().at("depth",default:1)) in (4,5) and inline-head(h)
  if content.has("children") {
    let head=none
    let tail=()
    let emit(head,tail)=block({set par(first-line-indent:0pt);h(2em);if tail.len()>0 {oni-run-in-headings(head + parbreak() + [#h(1em)#tail.join()], levels: (4, 5))} else {head}})
    for x in content.children {
      if head==none {
        if line-head(x){head=x}
        else {if x.func()==heading and x.fields().at("level",default:x.fields().at("depth",default:1))==1 {counter(figure.where(kind:"example")).update(0)};x}
      }
      else if x.func()==heading or (x.func()==parbreak and tail.len()>0) {
        emit(head,tail);head=none;tail=()
        if x.func()==heading {
          if line-head(x){head=x}
          else {if x.fields().at("level",default:x.fields().at("depth",default:1))==1 {counter(figure.where(kind:"example")).update(0)};x}
        }
      } else if tail.len()>0 or x.func() not in (parbreak,linebreak) and x!=[ ]{tail.push(x)}
    }
    if head!=none {emit(head,tail)}
  }else{content}
  }
  run-conditional(slots.body)
  if "appendix" in slots {
    let body=slots.appendix;let nodes=parts(body)
    let is-title(x)=x.func()==heading and x.fields().at("level",default:x.fields().at("depth",default:1))==1
    if not nodes.any(is-title){heading(numbering:none)[附录 A]}
    {
      set heading(numbering:(n,..rest)=>if rest.pos().len()==0 {[附录 #numbering("A",n)]}else{numbering("A.1",n,..rest.pos())})
      counter(heading).update(0)
      run-conditional(body)
    }
  }
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if named {
    let bios=authors.filter(a=>val(a,"biography")!="");if bios.len()>0 or "biography" in slots {
      heading(numbering:none)[作者简介]
      if "biography" in slots {slots.biography}
      for a in bios {tag([#a.name：],a.biography)}
    }
    if contacts not in (none,[]) {tag([联系方式：],contacts)}
    if "author-contact" in slots {slots.at("author-contact")}
  }
}
