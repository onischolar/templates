#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let all-units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super[\*]}]
  }).join(if english{[, ]}else{h(.8em)})
  let addresses(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let row(c,size:10.5pt,font:face,weight:"regular",pos:center,above:5.25pt,below:5.25pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{box(stroke:.35pt,radius:50%,inset:.8pt,text(size:.7em,str(n)))}
  let ank(i)=label("red-note-"+str(i))
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let end-c=counter("red-endnotes")
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  row(meta.title,size:21pt,font:sans,weight:"bold",above:11pt,below:8pt)
  if aa.len()>0{row(names(),size:12pt,above:4pt,below:4pt)}
  if units.len()>0{row([（#addresses()）])}
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <red-endnote>#super(link(ank(i),circ(i)))]
    }
  }
  {
    show footnote:n=>note-show(n)
    if has(s("abstract")){row([#text(font:sans,weight:"bold")[摘 要：]#s("abstract")],pos:left)}
    if meta.keywords_list.len()>0{row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],pos:left)}
    let hnum(..n)={let a=n.pos();let i=a.last()
      if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i#h(.5em)]}else{[]}
    }
    set heading(numbering:hnum)
    show heading:h=>block(width:100%,sticky:true,above:if h.level==1{11pt}else{5.25pt},below:5.25pt,{
      set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
      text(h,font:if h.level==1{sans}else{face},weight:if h.level<=2{"bold"}else{"regular"},size:if h.level==1{12pt}else{10.5pt})
    })
    set figure(gap:5.25pt,placement:none)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
      text(c,size:10.5pt)
    }))
    set table(stroke:.5pt,align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:3pt,y:2pt))
    show table:set text(size:10.5pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
    show table:t=>align(center,block(breakable:true,t))
    show figure.where(kind:table):f=>context{
      let bits=f.body.fields().at("children",default:(f.body,))
      let t=bits.first()
      if f.caption==none or t.func()!=table{f}
      else{
        let tail=bits.slice(1).join()
        let tr={show block:x=>if x.body.func()!=align{x.body};tail}
        let note={show block:x=>if x.body.func()==align{align(left,x.body.body)};tail}
        block(width:100%,above:10pt,below:10pt,breakable:true,{
          block(width:100%,sticky:true,below:5.25pt,{f.caption;align(center,tr)})
          {show block:set block(breakable:true);t}
          note
        })
      }
    }
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){{
      let ap-content=s("appendix")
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
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left)}
  }
  context{
    let ns=query(<red-endnote>)
    if ns.len()>0{
      block(width:100%,sticky:true,above:12pt,below:7pt,text(font:sans,weight:"bold")[注释])
      set par(first-line-indent:0pt,hanging-indent:1.3em,leading:5.25pt,spacing:5.25pt,justify:true)
      for n in ns{
        let (i,b)=n.value
        par([#metadata(none)#ank(i)#link(n.location(),circ(i))#h(.4em)#unnest(b)])
      }
    }
  }
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:12pt,below:7pt,text(font:sans,weight:"bold")[参考文献])
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let entries=slots.at("bib_entries",default:()).map(e=>{
      let v=corrections.find(x=>x.first()==e.key)
      if v!=none{e.insert("body",text(v.last()))}
      e
    })
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
    if entries.len()>0{oni-bib-default(entries:entries,mode:"grid",leading:5.25pt,entry-spacing:5.25pt)}
  }
  if has(g("title_en")){row(g("title_en"),size:13pt,font:latin-serif,weight:"bold",above:16pt,below:8pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){row(names(english:true),font:latin-serif)}
  if units.any(u=>en-unit(u.name)!=none){row([(#addresses(english:true))],font:latin-serif)}
  if has(s("abstract-en")){show footnote:n=>note-show(n);row([#text(weight:"bold")[Abstract: ]#s("abstract-en")],font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([#text(weight:"bold")[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pos:left)}
  if named and has(g("funding")){row(g("funding"),pos:left,above:12pt)}
  if named{
    let mail=if has(g("contact_email")){g("contact_email")}else{aa.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(g("postal_address")) or has(g("postcode")) or has(g("contact_phone")) or has(mail){
      row([#if has(g("postal_address")){[通讯地址：#g("postal_address")] }
        #if has(g("postcode")){[　邮编：#g("postcode")]}
        #if has(g("contact_phone")){[　电话：#g("contact_phone")]}
        #if has(mail){[　电子邮箱：#mail]}],pos:left)
    }
  }
}
