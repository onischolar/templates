#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}

#let oni-template(meta:(:), slots:(:)) = {
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let named=not val("is_blind")
  let people=if named{meta.at("authors",default:())}else{()}
  let pool=people.map(p=>p.affiliation_list).flatten().filter(u=>has(u.name))
  let keys=pool.map(u=>u.name).dedup()
  let index(k)=str(keys.position(x=>x==k)+1)
  let translated(k)=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(has)
  let point=10.5pt
  let pitch=15.6pt
  let gap=pitch - point
  let caption-size=9pt
  let note-size=7.5pt
  let simple(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(simple).join("")}else if x==[ ]{" "}else if x==parbreak() or x==linebreak(){"\n"}else{""}
  let pair(x)=simple(x).split(" || ")
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:gap)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif,sticky:false)=if has(x){
    block(below:gap,sticky:sticky,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
      run([#strong(k)#x],point,font:font)
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let authored=people.filter(p=>has(p.at(key,default:none)))
    let marked=authored.map(p=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in keys and (not en or translated(k)!=none)).dedup()
      [#p.at(key)#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),if en{point}else{14pt},font:if en{latin-serif}else{zh-fangsong})
      let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
      for k in visible{
        let item=if en{translated(k)}else{k}
        block(width:100%,sticky:true,above:0pt,below:2.9pt,{
            set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt,justify:false)
            run([#if keys.len()>1{index(k)+if en{". "}else{"."}}#item#if en and item!=translated(visible.last()){[;]}],point,font:if en{latin-serif}else{zh-serif})
        })
      }
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set text(font:zh-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let body-nodes=slots.body.at("children",default:(slots.body,))
  let first-heading=body-nodes.find(x=>x.func()==heading and x.at("depth",default:1)==1)
  let intro=first-heading!=none and first-heading.body in ([前言],[引言])
  set heading(numbering:(..nums)=>{
    let seq=nums.pos()
    if not (intro and seq.first()==1){
      numbering("1.1",seq.first() - if intro{1}else{0},..seq.slice(1))
    }
  })
  show heading:it=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if not (first!=none and it.location()==first.location() and it.body in ([前言],[引言])){
      block(width:100%,sticky:true,above:gap,below:gap,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
        let in-line=pair(it.body)
        run([#ns#if ns!=[]{h(.65em)}#if in-line.len()==2{in-line.first()}else{it.body}],point,weight:"bold")
        if in-line.len()==2{h(2em);run(in-line.last(),point)}
      })
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:note-size/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  // The engine emits native translated captions as unaligned extra blocks and notes as aligned blocks.
  let native-extra=block.where(above:.35em)
  let native-en(it,n,prefix)=block(width:100%,above:6.6pt,sticky:true,align(center,run([#prefix #n#h(.65em)#it.body],caption-size,font:latin-serif,weight:"bold")))
  show figure.where(kind:table):it=>context{
    set block(breakable:true)
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      let n=it.counter.display(it.numbering)
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:top):cap=>{
        cap
        show native-extra:e=>if e.body.func()!=align{native-en(e,n,[Tab.])}
        extras
      }
      it
    }else{it}
  }
  show figure.where(kind:image):it=>context{
    let step=pitch
    let n=it.counter.display(it.numbering)
    show figure.caption.where(position:bottom):cap=>{
      show native-extra:e=>if e.body.func()==align{e}else{native-en(e,n,[Fig.])}
      cap
    }
    if it.placement==none{block(above:step,below:step,it)}
    else{set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.caption:cap=>context{
    let k=if cap.kind==table{[表]}else{[图]}
    let n=cap.counter.display(cap.numbering)
    block(width:100%,sticky:cap.kind==table,breakable:false,{
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
      align(center,run([#k#n#h(.65em)#cap.body],caption-size))
    })
  }
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:center)
  show table:t=>{
    let top=t.children.first(default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(table.hline(stroke:.8pt),..top.children,
        table.hline(stroke:.45pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show table:set text(font:zh-serif,size:caption-size,top-edge:caption-size,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:line(length:31%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt,justify:false)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  let fn=if named{
    (([基金项目：],val("funding")),([作者简介：],val("first_author_bio")),([通信作者：],val("corresponding_author_bio")))
      .filter(((_,v))=>has(v))
  }else{()}
  center-line([#meta.title#if fn.len()>0 {
    footnote(numbering:_=>[],fn.map(((k,v))=>[#strong(k)#v]).join(linebreak()))
    counter(footnote).update(0)
  }],16pt,weight:"bold",after:14pt)
  profiles()
  field([摘要：],part("abstract"))
  field([关键词：],meta.at("keywords_list",default:()).join("; "))
  v(4pt)
  part("body")
  let by-key=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n").map(x=>x.replace(regex("^ *"),""))}else{()}
  let refs=slots.at("bib_entries",default:()).map(e=>{
    let stem=e.key+" = "
    let en=if e.lang=="zh" and e.key!=""{by-key.find(x=>x.starts-with(stem))}else{none}
    if en==none or en.len()==stem.len(){e}else{(..e,body:[#en.slice(stem.len()) \[#e.body\]])}
  })
  let matched=refs.map(e=>if e.lang=="zh" and e.key!=""{by-key.find(v=>v.starts-with(e.key+" = ") and v.len()>(e.key+" = ").len())})
  let unmatched=by-key.filter(v=>v not in (""," ") and v not in matched)
  if refs.len()>0 or has(part("bibliography")) or unmatched.len()>0{
    block(sticky:true,above:gap,below:gap,run([参考文献],point,weight:"bold"))
    set text(font:zh-serif,size:point,top-edge:point,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    manual-and-structured-bib(slots,mode:"hanging",entries:refs,hanging-indent:14pt,leading:2pt,entry-spacing:2pt)
    if unmatched.len()>0{
      block(above:4pt,[未匹配的英文译文（请核对引文键）：#unmatched.map(v=>text(v)).join(linebreak())])
    }
  }
  if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
    v(12pt)
    center-line(val("title_en"),14pt,font:latin-serif,after:8pt)
    profiles(en:true)
    field([Abstract: ],part("abstract-en"),font:latin-serif,sticky:true)
    field([Key words: ],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif,sticky:named and has(val("corresponding_author_en")))
    if named{field([Corresponding author: ],val("corresponding_author_en"),font:latin-serif)}
  }
}
