#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors}
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let uni=authors.map(units-of).flatten().dedup()
  let native-en(u)=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:"")).filter(x=>x!=none and x!="").at(0,default:"")
  let provided=p("institution_rows").split("\n").filter(x=>x!="")
  let provided-en=p("institution_rows_en").split("\n")
  let uni-en=p("affiliations_en").split("\n")
  let nam=p("authors_en").split("\n")
  let ac=p("author_affiliation_codes").split("\n")
  let manual=provided.len()>0
  let all=if manual{provided.dedup()}else{uni}
  let latin=latin-serif
  let cn=latin+zh-serif
  let hei=latin-sans+zh-sans
  let row(c,n:9pt,step:12.95pt,face:cn,w:"regular",centered:false,indent:0pt,just:false)=block(width:100%,{
    set text(font:face,weight:w,size:n,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:step - n,spacing:step - n,justify:just)
    if centered{align(center,c)}else{c}
  })
  let people(en:false)=authors.enumerate().map(((i,a))=>{
    let n=if en{let custom=nam.at(i,default:"");if custom!=""{custom}else{a.at("name_en",default:"")}}else{a.name}
    let affiliation=units-of(a)
    let idx=if manual{
      let effective=provided.map(x=>str(all.position(y=>y==x) + 1))
      let valid=range(1,provided.len() + 1).map(str)
      ac.at(i,default:"").replace("，",",").split(regex(" *, *")).filter(x=>x in valid).map(x=>effective.at(int(x) - 1)).dedup().join(",")
    }else if uni.len()>1 and affiliation.len()>0{affiliation.map(u=>str(uni.position(x=>x==u)+1)).join(",")}else{""}
    if n==""{[]}else{[#n#if idx!=""{super(idx)}]}
  }).filter(x=>x!=[]).join([, ])
  let units(en:false)={
    for (idx,a) in all.enumerate(){
      let u=if not en{a}else if manual{provided-en.at(provided.position(x=>x==a),default:"")}else{let custom=uni-en.at(idx,default:"");if custom!=""{custom}else{native-en(a)}}
      if u!=""{row([(#if all.len()>1{[#(idx + 1). ]}#u)],step:15.3pt,face:if en{latin}else{cn},centered:true)}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:72pt,right:103.75pt,top:99pt,bottom:133.35pt),
    header:context if here().page()>1{align(bottom,line(length:100%,stroke:.4pt))},
    header-ascent:14.8pt,
    footer:context if here().page()==1{align(top+center,text(size:10.5pt,font:latin)[1])},footer-descent:7pt)
  set text(font:cn,lang:meta.lang_code,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4.8pt,spacing:4.8pt,justify:true)
  v(39pt)
  row(meta.title,n:14.35pt,step:19pt,w:"bold",centered:true)
  if people()!=[]{v(18pt);row(people(),n:10.5pt,step:15.3pt,centered:true)}
  units()
  v(12pt)
  block(inset:(x:11.34pt),
    {
      let lab(x)=text(x,font:hei,weight:"bold")
      if "abstract" in slots{row([#lab([摘　要:])#h(.55em)#slots.abstract],indent:22.2pt,just:true)}
      if meta.keywords_list.len()>0{row([#lab([关 键 词:])#h(.55em)#meta.keywords_list.join("; ")],indent:22.2pt)}
      let cl=if g("clc")!=""{g("clc")}else{g("classification")}
      if g("msc")!="" or cl!=""{
        row([#if g("msc")!=""{[#lab([MR(2010) 主题分类号:]) #g("msc")]}#if g("msc")!="" and cl!=""{h(2em)}#if cl!=""{[#lab([中 图 分 类 号:]) #cl]}],indent:22.2pt)
      }
      row([#lab([文 献 标 识 码:]) A],indent:22.2pt)
    })
  if p("funding")!="" or p("author_bio")!=""{
    place(bottom,float:true,clearance:8pt,block(width:100%,{
      line(length:33%,stroke:.4pt);v(2pt)
      if p("funding")!="" {row([#strong[基金项目:] #p("funding")],indent:12pt)}
      if p("author_bio")!="" {row([#strong[作者简介:] #p("author_bio")],indent:12pt)}
    }))
  }
  v(20pt)
  let theorem=counter("jmath-theorem")
  set heading(numbering:"1.1")
  show heading: hh=>context{
    let component=if hh.numbering==none{[]}else{[#numbering(hh.numbering,..counter(heading).at(hh.location()))#h(.68em)]}
    block(sticky:true,width:100%,above:if hh.level==1{11.34pt}else{7pt},below:if hh.level==1{8.5pt}else{5pt},
      row(component+hh.body,n:if hh.level==1{11.95pt}else{10.5pt},step:15.3pt,w:"bold"))
  }

  set figure.caption(separator:[: ])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9.96pt,font:cn)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:9.96pt)
  show table:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.95pt,spacing:3.95pt)
  let environments=(definition:"定义",lemma:"引理",theorem:"定理",corollary:"推论",proposition:"命题",example:"例",remark:"注",proof:"证")
  show figure:f=>{
    if f.kind not in environments.keys(){f}else{
      let label=environments.at(f.kind)
      let name=upper(f.kind.first())+f.kind.slice(1)
      let numbered=f.kind not in ("proof","remark")
      if numbered{theorem.step()}
      context {
        let serial=if numbered{[#calc.max(1,counter(heading).get().first()).#theorem.display("1")]}else{[]}
        [#metadata((loc:f.location(),kind:f.kind,num:serial))<whu-env-index>]
        show strong:q=>{
          let w=q.body
          let children=w.at("children",default:(w,))
          let first=children.first(default:[])
          if first.at("text",default:"").starts-with(name){text(weight:"bold")[#label#if serial!=[]{[ #serial]}]}
          else{q}
        }
        f
      }
    }
  }
  show ref:r=>context {
    let o=r.element
    if o==none or o.func()!=figure or o.kind not in environments.keys(){r}
    else{
      let hit=query(<whu-env-index>).find(q=>q.value.loc==o.location())
      if hit==none{r}else{link(o.location())[#environments.at(hit.value.kind)#if hit.value.num!=[]{[ #hit.value.num]}]}
    }
  }
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  let show-section(bits)=if bits.len()>0{context {
    let index=calc.max(1,counter(heading).get().first())
    set math.equation(numbering:n=>[(#index.#n)],number-align:right,supplement:[式])
    bits.join()
  }}
  let bits=()
  for elem in (if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}){
    if elem.func()==heading and elem.at("depth",default:1)==1{
      show-section(bits);bits=()
      counter(math.equation).update(0);theorem.update(0)
      elem
    }else{bits.push(elem)}
  }
  show-section(bits)
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  let refs=slots.at("bibliography",default:none)
  if refs not in (none,[],[ ]){
    v(13pt);block(sticky:true,row([参 考 文 献],n:11.95pt,step:16pt,w:"bold",centered:true));v(7pt)
    set text(size:9pt)
    render-bib(refs,leading:3.95pt,entry-spacing:3.1pt)
  }
  if g("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(20pt)
    if g("title_en")!=""{block(sticky:true,row(upper(g("title_en")),n:11.95pt,step:16pt,face:latin,w:"bold",centered:true))}
    if people(en:true)!=[]{v(14pt);row(people(en:true),n:10.5pt,step:15.3pt,face:latin,centered:true)}
    units(en:true)
    v(6pt)
    if "abstract-en" in slots{row([#strong[Abstract:] #slots.at("abstract-en")],face:latin,indent:21pt,just:true)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin,indent:21pt)}
    if g("msc")!=""{row([#strong[2010 MR Subject Classification:] #g("msc")],face:latin,indent:21pt)}
  }
  if "appendix" in slots{
    show figure.where(kind:table):f=>context{
      if measure(f,width:419.52pt).height < 90mm{block(breakable:false,f)}else{f}
    }
    {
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
    }
  }
}
