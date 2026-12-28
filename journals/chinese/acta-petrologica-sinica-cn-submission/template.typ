#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let p(v)=v!=none and v!="" and v!=[]
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let aff=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let q=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if q!=none{q.name_en}
  }
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  let label-field(k,c,en:false)={
    set text(font:if en{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,justify:true)
    block(width:100%,[#strong(k)#h(.8em)#c])
  }
  let funding=named and p(get("funding"))
  let biolines=(
    if named and p(get("first_bio")){[#strong([第一作者简介：])#get("first_bio")]},
    if named and p(get("corresponding_bio")){[#strong([通讯作者：])#get("corresponding_bio")]},
    if named and not p(get("corresponding_bio")){
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()>0{[#strong([通讯作者：])#contacts.map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")]}
    },
  ).filter(x=>x!=none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:20mm,bottom:22mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:10pt,below:4.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-serif)
  set footnote(numbering:n=>{
    if funding and n==1{"*"}else if biolines.len()>0 and n==(if funding{2}else{1}){""}else{numbering("1",calc.max(1,n - int(funding) - int(biolines.len()>0)))}
  })
  set footnote.entry(separator:line(length:32%,stroke:.5pt),gap:3.5pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set align(left)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,above:5pt,below:5pt,align(left,it))
  // Native figure identity and counter remain; move the bridge's translated caption
  // to the same sticky title block as the Chinese table caption, before the table.
  show figure.where(kind:table): f=>context {
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let notes={show block:b=>if b.body.func()==align{b};tail}
      show block:set block(breakable:true)
      block(width:100%,sticky:true,above:8pt,below:5pt,{
        f.caption
        align(left,text(size:9pt,eng))
      })
      t
      notes
      v(8pt)
    }
  }
  show figure.where(kind:image): f=>context {
    show grid: g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or parts.len() < 2{f}
    else{
      let panel=parts.first()
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let notes={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,above:8pt,below:8pt,{
        align(center,panel)
        f.caption
        align(left,text(size:9pt,eng))
        notes
      })
    }
  }
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  block(width:100%,sticky:true,above:0pt,below:15pt,plain([#text(font:zh-sans,size:23pt,meta.title)#if funding{footnote(get("funding"))}]))
  if named and authors.len()>0{
    let fmt(a,en:false)={
      let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in aff).dedup().map(u=>str(aff.position(x=>x==u)+1))
      [#if en{a.name_en}else{a.name}#if aff.len()>1 and nums.len()>0{super(nums.join(","))}]
    }
    plain(text(font:zh-fangsong,size:14pt,[#authors.map(a=>fmt(a)).join("　")#if biolines.len()>0{footnote(biolines.join(linebreak()))}]))
    parbreak()
    let en=authors.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{plain(text(font:latin-serif,size:12pt,en.map(a=>fmt(a,en:true)).join(", ")));parbreak()}
    if aff.len()>0{
      for (i,u) in aff.enumerate(){
        plain(text(size:9pt,[#if aff.len()>1{[#(i+1). ]}#u]));parbreak()
      }
      for (i,u) in aff.enumerate(){
        if p(trans(u)){plain(text(font:latin-serif,size:9pt,style:"italic",[#if aff.len()>1{[#(i+1). ]}#trans(u)]));parbreak()}
      }
    }
  }
  v(10pt)
  if p(get("title_en")){block(width:100%,sticky:true,plain(text(font:latin-serif,size:12pt,weight:"bold",get("title_en"))))}
  if "abstract-en" in slots {label-field([Abstract],slots.at("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{label-field([Key words],meta.keywords_en_list.join("; "),en:true)}
  if "abstract" in slots {label-field([摘　要],slots.abstract)}
  if meta.keywords_list.len()>0{label-field([关键词],meta.keywords_list.join("；"))}
  if p(get("clc")){label-field([中图法分类号],get("clc"))}
  v(8pt)
  slots.body
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
  if named and "acknowledgements" in slots{label-field([致谢],slots.acknowledgements)}
  let manual=slots.at("bib_manual",default:none)
  if manual not in (none,[],[ ],"") or slots.bib_entries.len()>0{
    let tr=(:)
    if p(get("translated_refs")){
      for ln in get("translated_refs").split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{tr.insert(q.first(),q.slice(1).join("="))}
      }
    }
    if slots.bib_entries.any(e=>e.label!=none){
      heading(numbering:none)[References]
      set text(font:latin-serif,size:9pt)
      if manual not in (none,[],[ ],""){
        render-bib(manual,size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:1.5em)
      }
      let numeric=slots.bib_entries.map(e=>{
        if e.lang=="zh" and p(tr.at(e.key,default:none)){
          e.insert("body",[#e.body#linebreak()#text(font:latin-serif,tr.at(e.key))])
        }
        e
      })
      oni-bib-default(mode:"hanging",entries:numeric,hanging-indent:1.5em,leading:3pt,entry-spacing:3pt)
    }else{
      let entries=slots.bib_entries.sorted(key:e=>e.order)
      let plain-text(c)={
        if c.has("text"){c.text}
        else if c.has("children"){c.children.map(plain-text).join("")}
        else if c.has("body"){plain-text(c.body)}
        else{""}
      }
      let primary=entries.filter(e=>e.lang!="zh" or p(tr.at(e.key,default:none))).sorted(key:e=>lower(if e.lang=="zh"{tr.at(e.key)}else{plain-text(e.body)}))
      let chinese=entries.filter(e=>e.lang=="zh")
      let ent(e,c,target:true)={
        set par(first-line-indent:0pt,hanging-indent:1.5em,leading:3pt,spacing:3pt,justify:true)
        [#par(c)#if target and e.target!=none{label(e.target)}]
      }
      if primary.len()>0 or manual not in (none,[],[ ],""){
        heading(numbering:none)[References]
        {
          set text(font:latin-serif,size:9pt)
          if manual not in (none,[],[ ],""){
            render-bib(manual,size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:1.5em)
          }
          for e in primary{ent(e,if e.lang=="zh"{tr.at(e.key)}else{e.body})}
        }
      }
      if chinese.len()>0{
        heading(level:2,numbering:none)[附中文参考文献]
        {
          set text(size:9pt)
          for e in chinese{ent(e,e.body,target:not p(tr.at(e.key,default:none)))}
        }
      }
    }
  }
  if "references-cn" in slots{
    heading(level:2,numbering:none)[附中文参考文献]
    {set text(size:9pt);set par(first-line-indent:0pt,hanging-indent:1.5em,leading:3pt,spacing:3pt);slots.at("references-cn")}
  }
  if "attached-figures" in slots{heading(numbering:none)[附图及说明];slots.at("attached-figures")}
  if "attached-tables" in slots{heading(numbering:none)[附表及说明];slots.at("attached-tables")}
  if "plates" in slots{heading(numbering:none)[附图版及说明];slots.plates}
}
