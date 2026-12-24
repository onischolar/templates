#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=au.map(own).flatten()
  let units(a)=own(a).map(u=>u.name).dedup().map(k=>{
    let e=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if e==none{k}else{e.name_en}
  })
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let lead=1.8pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set document(title:meta.title,author:au.map(nm))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(justify:false,leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  let head1(t)=block(width:100%,sticky:true,above:6pt,below:6pt,text(size:14pt,top-edge:14pt,weight:"bold",t))
  align(left,head1(meta.title))
  if not blind{
    for a in au{
      let m=a.at("email",default:"")
      block(width:100%,below:6pt,{
        strong(nm(a))
        let uu=units(a)
        if uu.len()>0{linebreak();uu.join("; ")}
        if has(m){linebreak();link("mailto:"+m,m.replace(regex("[@._+/-]"),x=>x.text+str(sym.zws)))}
      })
    }
    if au.len()>0 and has(get("affiliation_countries")){get("affiliation_countries");parbreak()}
  }
  let ab=slots.at("abstract",default:none)
  if has(ab){head1("Abstract");ab;parbreak()}
  let kw=get("keywords_list",d:())
  if kw.len()>0{[#emph[Keywords:] #kw.join(", ")];parbreak()}
  set heading(numbering:none)
  show heading:e=>{
    if e.level==1{head1(e.body)}
    else if e.level==2{block(width:100%,sticky:true,above:6pt,below:6pt,text(size:12pt,top-edge:12pt,underline(strong(emph(e.body)))))}
    else{[#h(.5in)#strong(e.body+[.])#h(.33em)]}
  }
  set math.equation(numbering:"(1)",number-align:end)
  show figure:f=>align(left,f)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,y:3pt),stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show figure.caption:c=>{
    set par(first-line-indent:0pt)
    align(left,if c.numbering==none{c.body}else{[#strong[#c.supplement #c.counter.display(c.numbering).] #emph(c.body)]})
  }
  let kind=<teslej-note>
  let dest(i)=label("teslej-end-"+str(i))
  let marker(note)=context{
    let i=query(selector(kind).before(here(),inclusive:false)).len()+1
    [#metadata(note.body)#kind#link(dest(i),"["+str(i)+"]")]
  }
  let convert(node)={
    if node.func()==footnote and node.has("body"){marker(node)}
    else if node.has("children"){
      let runin=false
      for x in node.children{
        if runin and x.func()==parbreak{runin=false}
        else{
          convert(x)
          let level=if x.has("level"){x.level}else if x.has("depth"){x.depth}else{1}
          runin=x.func()==heading and level>=3
        }
      }
    }
    else if node.func()==strong{strong(convert(node.body))}
    else if node.func()==emph{emph(convert(node.body))}
    else{node}
  }
  convert(slots.body)
  if not blind and has(slots.at("acknowledgements",default:none)){head1("Acknowledgements");slots.acknowledgements}
  context{
    let notes=query(kind)
    if notes.len()>0{
      head1("Endnotes")
      for (i,x) in notes.enumerate(){
        [#metadata(none)#dest(i+1)#link(x.location(),"["+str(i+1)+"]") #x.value]
        parbreak()
      }
    }
  }
  let entries=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    head1("References")
    (slots.at("bib_manual", default: none))
      if entries.len()>0{oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.5in,leading:lead,entry-spacing:lead+6pt)}
  }
  if has(slots.at("appendix",default:none)){convert(slots.appendix)}
}
