#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let setp(x)=x not in ("",none,[],())
  let named=not val("is_blind")
  let people=if named{meta.at("authors",default:())}else{()}
  let units=people.map(p=>p.at("affiliation_list",default:())).flatten().filter(u=>setp(u.name))
  let by-unit=units.map(u=>u.name).dedup()
  let english(k)=units.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(setp)
  let index(k)=str(by-unit.position(u=>u==k)+1)
  let run(x,size,font:zh-serif,bold:false)=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x)
  let center-line(x,size,font:zh-serif,bold:false,space:6pt)=if setp(x){
    block(width:100%,sticky:true,below:space,align(center,{set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt);run(x,size,font:font,bold:bold)}))
  }
  let profiles(en:false)={
    let k=if en{"name_en"}else{"name"}
    let actual=people.filter(a=>setp(a.at(k,default:none)))
    let keys=actual.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().dedup()
    if actual.len()>0{
      center-line(actual.map(a=>{
        let us=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in by-unit and (not en or english(x)!=none)).dedup()
        [#a.at(k)#if by-unit.len()>1 and us.len()>0{super(us.map(index).join(","))}]
      }).join(if en{", "}else{"，"}),12pt,font:if en{latin-serif}else{zh-kai})
      let lines=by-unit.filter(u=>u in keys and (not en or english(u)!=none)).map(u=>[
        #if by-unit.len()>1{index(u)+". " }#if en{english(u)}else{u}
      ])
      if lines.len()>0{center-line(lines.join(if en{"; "}else{"；"}),10.5pt,font:if en{latin-serif}else{zh-serif})}
    }
  }
  let field(k,x,font:zh-serif,size:10.5pt)=if setp(x){
    block(below:4.5pt,{set par(first-line-indent:0pt,justify:true,leading:4pt,spacing:4pt);run([#strong(k)#x],size,font:font)})
  }
  let summary(en:false)={
    let ids=("purpose","methods","results","conclusion")
    let titles=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let bits=ids.enumerate().map(((i,k))=>{
      let x=val("abstract_"+k+if en{"_en"}else{""})
      if setp(x){[#strong(if en{titles.at(i)+": "}else{"〖"+titles.at(i)+"〗"})#x]}
    }).filter(setp)
    let original=part(if en{"abstract-en"}else{"abstract"})
    if bits.len()==4{bits.join(if en{" "}else{h(.65em)})}
    else if setp(original){original}
    else if bits.len()>0{bits.join(if en{" "}else{h(.65em)})}
  }
  let get(k,l)={
    let raw=val(k)
    if setp(raw){
      let entry=raw.split("\n").find(t=>t.starts-with(l+"="))
      if entry!=none{entry.slice(l.len()+1)}
    }
  }
  let hline(stroke)=table.hline(stroke:stroke)
  let lead=7pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(columns:2,width:216mm,height:303mm,margin:(x:22mm,y:25mm),header:none,footer:none)
  set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let heading-parts=(slots.at("body",default:[]),slots.at("appendix",default:[])).filter(x=>x!=none).map(x=>if x.has("children"){x.children}else{(x,)}).flatten()
  let first-heading=heading-parts.find(x=>x.func()==heading and x.depth==1)
  let un=first-heading!=none and first-heading.body in ([引言],[前言])
  set heading(numbering:(..nums)=>{
    let seq=nums.pos()
    if not (un and seq.len()==1 and seq.first()==1){
      numbering("1.1",seq.first()-if un{1}else{0},..seq.slice(1))
    }
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:1):h1=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if first!=none and h1.location()==first.location() and h1.body in ([引言],[前言]){
      block(sticky:true,above:9pt,below:6pt,align(left,run(h1.body,14pt,font:zh-sans,bold:true)))
    }else{h1}
  }
  set block(spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let step=text.size+par.leading
    if it.placement==none{set block(above:step, below:step);it}
    else{set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.caption:cap=>context{
    let tab=cap.kind==table
    let own=cap.counter.get().first()
    let code=(if tab{"表"}else{"图"})+str(own)
    let en=get("captions_en",code)
    let n1=get("notes_zh",code)
    let n2=get("notes_en",code)
    block(width:100%,breakable:false,sticky:tab,above:2pt,below:2pt,{
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      align(center,run([#code#h(.7em)#cap.body],10.5pt,bold:true))
      if setp(en){
        align(center,run([#if tab{[Table]}else{[Figure]} #own#h(.7em)#en],10.5pt,font:latin-serif,bold:true))
      }
      if not tab{
        if setp(n1){align(left,run([注：#n1],9pt))}
        if setp(n2){align(left,run([Note: #n2],9pt,font:latin-serif))}
      }
    })
  }
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center)
  show table.cell:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>context{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(c=>c.func() in (table.hline,table.vline)){
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(hline(.8pt),..head.children,hline(.45pt)),..t.children.slice(1),hline(.8pt))
    }else{
      t
      let k="表"+str(counter(figure.where(kind:table)).get().first())
      let a=get("notes_zh",k)
      let b=get("notes_en",k)
      if setp(a) or setp(b){
        block(width:100%,above:3pt,breakable:false,{
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
          if setp(a){run([注：#a],9pt)}
          if setp(b){if setp(a){linebreak()};run([Note: #b],9pt,font:latin-serif)}
        })
      }
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(separator:line(length:30%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  set columns(gutter:8mm)
  let notes=(("基金项目：",val("funding")),("第一作者简介：",val("first_author_bio")),("导师或通信作者简介：",val("corresponding_author_bio"))).filter(((_,x))=>setp(x))
  place(top,scope:"parent",float:true,clearance:0pt,{
  center-line(meta.title,17pt,font:zh-sans,bold:true,space:8pt)
  profiles()
  field([摘要：],summary(),size:9pt)
  field([关键词：],meta.at("keywords_list",default:()).join("；"),size:9pt)
  if setp(val("clc")) or setp(val("document_code")){
    field([],[
      #if setp(val("clc")){[#strong[中图分类号：]#val("clc")]}
      #if setp(val("document_code")){if setp(val("clc")){h(2em)};[#strong[文献标志码：]#val("document_code")]}
    ])
  }
  center-line(val("title_en"),15pt,font:latin-serif,bold:true)
  profiles(en:true)
  field([Abstract: ],summary(en:true),font:latin-serif)
  field([Keywords: ],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif)
  v(8pt)
  })
  if named and notes.len()>0{place(bottom,scope:"parent",float:true,clearance:6pt,block(width:100%,{
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
   line(length:30%,stroke:.45pt);v(3pt)
   notes.map(((k,x))=>[#strong(k)#x]).join(linebreak())
  }))}
  {
    part("body")
    let subsection(x)=block(sticky:true,above:10pt,below:5pt,run(x,13pt,font:zh-sans,bold:true))
    if named and setp(part("acknowledgements")){subsection([致谢]);part("acknowledgements")}
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or setp(part("bibliography")){
      subsection([参考文献])
      manual-and-structured-bib(slots,mode:"hanging",entries:refs,hanging-indent:2em,leading:4pt,entry-spacing:4pt)
    }
    if setp(part("appendix")){{
      let ap-content=part("appendix")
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
        run.join()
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
  }
}
